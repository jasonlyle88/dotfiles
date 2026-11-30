# shellcheck shell=bash

################################################################################
# Setup codex
################################################################################

# Setup codex home directory
export CODEX_HOME="${HOME}/.config/codex"

if [[ "${OSTYPE}" == "darwin"* ]]; then
    launchctl setenv CODEX_HOME "${CODEX_HOME}"
fi
