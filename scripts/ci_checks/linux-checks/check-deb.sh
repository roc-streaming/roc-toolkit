#!/usr/bin/env bash
set -euo pipefail

REF_FILE=${REF_FILE-"/tmp/rev.wav"}
REF_FILE_BEGIN=${REF_FILE_BEGIN-5}
REF_FILE_END=${REF_FILE_END-$((REF_FILE_BEGIN+10))}
REF_FILE_DURATION=$((REF_FILE_END-REF_FILE_BEGIN))

deb_arch=${1-}

proxy_ready="$HOME/proxy.pid"
recv_ready="$HOME/recv.pid"
dump_wav="$HOME/out.wav"
venv="$HOME/roc-cmp-venv"

proxy_job=""
recv_job=""

###############################################################################

uvr() {
  "$venv/bin/$1" "${@:2}"
}

start_proxy() {
  rm -f "$proxy_ready"
  uvr udp-proxy --bind 127.0.0.1 --seed 1 --ready-file "$proxy_ready" \
    --stream "12101:127.0.0.1:12001,loss=$1" \
    --stream "12102:127.0.0.1:12002,loss=$1" \
    --stream "12103:127.0.0.1:12003,loss=$1" &
  proxy_job=$!
}

stop_proxy() {
  if [[ -s $proxy_ready ]]; then
    kill "$(cat "$proxy_ready")"
  else
    echo "Proxy isn't running!"
    exit 1
  fi
  wait "$proxy_job" || true
  rm -f "$proxy_ready"
}

send() {
  local do_fec=${1-0}
  local to=$((REF_FILE_DURATION+5))
  if [[ $do_fec == 1 ]]; then
    timeout ${to}s roc-send -i file:"$REF_FILE" -s rtp+rs8m://127.0.0.1:12101 \
      -r rs8m://127.0.0.1:12102 \
      -c rtcp://127.0.0.1:12103
  else
    timeout ${to}s roc-send -i file:"$REF_FILE" -s rtp://127.0.0.1:12101 \
      -c rtcp://127.0.0.1:12103
  fi
}

start_recv() {
  local do_fec=${1-0}
  rm -f "$recv_ready" "$dump_wav"
  if [[ $do_fec == 1 ]]; then
    roc-recv \
      -s rtp+rs8m://127.0.0.1:12001 \
      -r rs8m://127.0.0.1:12002 \
      -c rtcp://127.0.0.1:12003 \
      --target-latency=100ms \
      -o "file://$dump_wav" &
    recv_job=$!
  else 
    roc-recv \
      -s rtp://127.0.0.1:12001 \
      -c rtcp://127.0.0.1:12003 \
      --target-latency=100ms \
      -o "file://$dump_wav" &
    recv_job=$!
  fi
  echo "$recv_job" > "$recv_ready"
  # roc-recv has no ready-file, give it time to bind ports
  sleep 2
}

stop_recv() {
  if [[ -s $recv_ready ]]; then
    kill "$(cat "$recv_ready")"
  else
    echo "Receiver isn't running!"
    exit 1
  fi
  # wait until receiver exits and finalizes wav file
  wait "$recv_job" || true
  rm -f "$recv_ready"
}

score_dump() {
  local scenario=$1
  local low_thresh=$2
  local high_thresh=$3
  uvr roc-cmp --json --min-score "$low_thresh" --max-score "$high_thresh" \
    "$REF_FILE" "$dump_wav" \
    | tee "$HOME/${scenario}.json"
}

wait_file() {
  local file=$1
  local pid=$2
  local timeout=${3-60}
  local elapsed=0
  until [[ -s $file ]]; do
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "Process $pid exited before creating $file"
      exit 1
    fi
    if (( elapsed >= timeout )); then
      echo "Timed out after ${timeout}s waiting for $file"
      exit 1
    fi
    sleep 1
    elapsed=$((elapsed+1))
  done
}

banner() {
  { set +x; } 2>/dev/null
  printf '\n\033[1;34m%s\n%s\n%s\033[0m\n\n' \
    "===============================" "$*" "===============================" >&2
  set -x
}

###############################################################################

if [[ $deb_arch != 'amd64' && $deb_arch != 'armhf' && $deb_arch != 'arm64' ]]; then
  echo "check-deb.sh: Argument must be debian architecture (amd64, armhf, arm64)"
  exit 1
fi

apt update
apt install -y --no-install-suggests \
  curl ca-certificates git \
  /roc-toolkit/libroc-dev_*_"${deb_arch}".deb \
  /roc-toolkit/libroc_*_"${deb_arch}".deb /roc-toolkit/roc_*_"${deb_arch}".deb
dpkg -L libroc-dev libroc roc
roc-send --version
roc-recv --version

if [[ $deb_arch == 'armhf' ]]; then
  apt install -y --no-install-recommends \
    python3 python3-numpy python3-scipy python3-soundfile python3-yaml
fi

# install uv
curl -LsSf https://astral.sh/uv/install.sh -o "$HOME/uv-installer.sh"
UV_INSTALL_DIR="$HOME/.local/bin" UV_NO_MODIFY_PATH=1 sh "$HOME/uv-installer.sh"
export PATH="$HOME/.local/bin:$PATH"

git clone https://github.com/roc-streaming/roc-cmp.git $HOME/roc-cmp

# uv picks system python if it's installed (armhf only), so the venv sees
# Debian packages; elsewhere, uv downloads python and deps come from uv.lock
uv venv --system-site-packages "$venv"
if [[ $deb_arch != 'armhf' ]]; then
  uv export --project "$HOME/roc-cmp" --frozen --no-dev --no-emit-project \
    | uv pip install --python "$venv" -r -
fi
uv pip install --python "$venv" --no-deps -e "$HOME/roc-cmp"

set -x

if [[ ! -e $REF_FILE ]]; then
  echo "Converting reference file $REF_FILE"
  uvr roc-cmp --reference-path="$REF_FILE" \
    --reference-start "$REF_FILE_BEGIN" \
    --reference-end "$REF_FILE_END"
else
  echo "Reference file: $REF_FILE"
fi

# Test scenarios
while read -r scenario loss_rate low_thresh high_thresh do_fec <&5; do
  case $scenario in ''|'#'*) continue ;; esac

  echo "::group::$scenario"
  banner "$scenario: loss ${loss_rate}%, FEC ${do_fec}"

  start_proxy "$loss_rate"
  wait_file "$proxy_ready" "$proxy_job"
  start_recv "$do_fec"
  send "$do_fec"
  stop_recv

  echo "$dump_wav is ready, scoring..."
  score_dump "$scenario" "$low_thresh" "$high_thresh"
  rm -f "$dump_wav"
  stop_proxy
  echo "::endgroup::"
done 5<<EOF
# scenario  loss_rate low_thresh    high_thresh   do_fec
  perfect   0         93            100           0
  recover   3         93            100           1
  lossy     3         0             80            0
EOF
