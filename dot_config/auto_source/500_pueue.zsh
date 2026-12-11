# shellcheck shell=bash

################################################################################
# Setup pueue
################################################################################

if ! command -v pueue 1>/dev/null 2>&1; then
    return 0
fi

export PUEUE_CONFIG_PATH="${XDG_CONFIG_HOME}/pueue/pueue.yml"
export PUEUE_PUEUE_DIRECTORY="${XDG_DATA_HOME}/pueue"
export PUEUE_RUNTIME_DIR="${XDG_RUNTIME_DIR}/pueue-${USER}"
export PUEUE_UNIX_SOCKET_PATH="${PUEUE_RUNTIME_DIR}/pueue-${USER}.socket"
export PUEUE_PID_PATH="${PUEUE_RUNTIME_DIR}/pueue-${USER}.pid"

# Make the pueue runtime directory with restricted permissions if
# it doesn't already exist
if [[ ! -d "${PUEUE_RUNTIME_DIR}" ]]; then
    mkdir -p "${PUEUE_RUNTIME_DIR}"
    chmod 700 "${PUEUE_RUNTIME_DIR}"
fi

# Startup the daemon if not already running
if ! pueue status 1>/dev/null 2>&1; then
    rm -f "${PUEUE_PID_PATH}"
    pueued -d 1>/dev/null
fi
