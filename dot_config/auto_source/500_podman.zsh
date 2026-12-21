# shellcheck shell=bash

################################################################################
# Setup Podman
################################################################################

# On linux machines, make sure the user podman socket is enabled:
# systemctl --user enable --now podman.socket

if ! command -v podman 1>/dev/null 2>&1; then
    return 0
fi

############################################################
# Docker compatibility
############################################################
() {
    # Start with clean Zsh defaults and prevent changes from leaking out
    emulate -L zsh

    local socket_path
    local machine_name
    local vm_socket

    # Get machine name
    machine_name="$(podman machine info --format '{{.Host.CurrentMachine}}' 2>/dev/null)" || return 0

    if [[ -n "${machine_name}" ]]; then
        # Process devices that use a Podman machine.

        # Get the socket path and check that it is a socket that exists.
        socket_path="$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}' "$machine_name" 2>/dev/null)" || return 0
        [[ -S $socket_path ]] || return 0

        vm_socket=$(podman --url "unix://$socket_path" info --format '{{.Host.RemoteSocket.Path}}' 2>/dev/null) || return 0
        vm_socket=${vm_socket#unix://}
        [[ $vm_socket == /* ]] || return 0

        export DOCKER_HOST="unix://$socket_path"
        export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE="$vm_socket"

        if command -v launchctl 1>/dev/null 2>&1; then
            # Make the same settings available to newly launched macOS GUI apps.
            launchctl setenv DOCKER_HOST "$DOCKER_HOST" 2>/dev/null || true
            launchctl setenv TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE "$TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE" 2>/dev/null || true
        fi
    else
        # Process devices that run Podman machines natively.

        # Get the socket path and check that it is a socket that exists.
        socket_path="$(podman info --format '{{.Host.RemoteSocket.Path}}' 2>/dev/null)" || return 0
        [[ -S $socket_path ]] || return 0

        export DOCKER_HOST="unix://$socket_path"
    fi
}

############################################################
# Podman compose settings
############################################################

# do not show warning message that 'podman compose' is executing an external binary
# export PODMAN_COMPOSE_WARNING_LOGS=false

# Configure Docker-compatible clients to use the local Podman service.
# On Linux, enable the rootless service with: systemctl --user enable --now podman.socket
