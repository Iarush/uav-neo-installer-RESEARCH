#!/usr/bin/env bash

# Git LFS helpers for the simulator, sourced by setup.sh and update.sh.
# Uses their log, log_silent and run_cmd.
# The simulator build keeps its largest file in Git LFS. Without git-lfs, the
# clone still succeeds but leaves a ~130-byte pointer file in its place.

# Install and enable git-lfs. Call before deleting the old simulator, so a
# failure here leaves the student's working copy alone.
ensure_git_lfs() {
    if ! git lfs version > /dev/null 2>&1; then
        log "Installing Git LFS (needed to download the simulator)..."
        if [ "$PLATFORM" == 'mac' ]; then
            run_cmd brew install git-lfs
        else
            run_cmd sudo apt update
            run_cmd sudo apt install -y git-lfs
        fi
    fi

    # --skip-repo: set up the user's git config only, no hooks in the current repo.
    if git lfs version > /dev/null 2>&1 && run_cmd git lfs install --skip-repo; then
        return 0
    fi

    log ""
    echo -e "\e[1;31m[ERROR] Git LFS could not be installed or enabled. Cannot download the simulator.\e[0m"
    log "Your existing simulator folder, if you have one, was not changed."
    if [ "$PLATFORM" == 'mac' ]; then
        log "Try running: brew install git-lfs && git lfs install"
    else
        log "Try running: sudo apt update && sudo apt install git-lfs && git lfs install"
    fi
    log "Then run this script again. If it still fails, send your instructor this log: $LOG_FILE"
    return 1
}

# Print any Git LFS pointer files left in folder $1; no output means none.
find_lfs_pointers() {
    find -L "$1" -type f -size -1024c \
        -exec grep -l '^version https://git-lfs\.github\.com/spec/v1' {} + 2>/dev/null
}
