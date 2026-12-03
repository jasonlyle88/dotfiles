# shellcheck shell=bash

################################################################################
# Setup custom colors
################################################################################

# Unset LS_COLORS if it is defined but empty
# This can prevent issues for tools that rely on LS_COLORS being unset rather than empty
if [[ -v LS_COLORS && -z $LS_COLORS ]]; then
    unset LS_COLORS
fi
