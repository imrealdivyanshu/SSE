#!/usr/bin/env bash
set -e

IMAGE_NAME="vuln32"
WORKDIR="/work"
BINARY="rop"

echo "[*] Building Docker image..."
docker build -t ${IMAGE_NAME} .

echo "[*] Running container (will disable ASLR inside)..."
docker run --rm -it \
  --cap-add=SYS_PTRACE \
  --security-opt seccomp=unconfined \
  --privileged \
  -v "$(pwd):${WORKDIR}" \
  ${IMAGE_NAME} \
  /bin/bash -c "
    set -e
    cd ${WORKDIR}

    echo '[*] Disabling ASLR inside container...'
    echo 0 > /proc/sys/kernel/randomize_va_space
    
    echo '[*] ASLR status (should be 0):'
    cat /proc/sys/kernel/randomize_va_space
    echo

    echo
    echo '[*] Binary file information:'
    file ${BINARY}

    echo
    echo '[*] Running checksec:'
    if command -v checksec >/dev/null 2>&1; then
      checksec --file=${BINARY}
    else
      echo '[!] checksec not found in container'
    fi

    echo
    echo '[*] NOTES:'
    echo '    ✓ ASLR is DISABLED - addresses are consistent'
    echo '    ✓ Stack canary is DISABLED'
    echo '    ✓ PIE is DISABLED'
    echo '    ✓ Ready for exploitation!'
    echo
    echo '    Debug with:  gdb ./${BINARY}'
    echo

    echo '[*] Launching interactive shell...'
    exec /bin/bash
  "
