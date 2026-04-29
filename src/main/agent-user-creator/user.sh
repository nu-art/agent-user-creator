#!/bin/bash

AUC_USER="claude-dev"
AUC_USER_REALNAME="Claude Dev"
AUC_USER_HOME="/Users/${AUC_USER}"

auc.user.exists() {
  id "${AUC_USER}" &>/dev/null
}

auc.user.create() {
  if auc.user.exists; then
    log.info "User '${AUC_USER}' already exists — skipping creation"
    return 0
  fi

  log.info "Creating isolated user '${AUC_USER}'..."

  local next_uid
  next_uid=$(dscl . -list /Users UniqueID | awk '{print $2}' | sort -n | awk 'BEGIN{u=501} $1>=u{u=$1+1} END{print u}')

  # sysadminctl is the modern macOS API; fall back to dscl if unavailable.
  if ! sysadminctl -addUser "${AUC_USER}" \
      -fullName "${AUC_USER_REALNAME}" \
      -UID "${next_uid}" \
      -shell /bin/zsh \
      -home "${AUC_USER_HOME}" 2>/dev/null; then

    dscl . -create "/Users/${AUC_USER}"
    dscl . -create "/Users/${AUC_USER}" UserShell /bin/zsh
    dscl . -create "/Users/${AUC_USER}" RealName "${AUC_USER_REALNAME}"
    dscl . -create "/Users/${AUC_USER}" UniqueID "${next_uid}"
    dscl . -create "/Users/${AUC_USER}" PrimaryGroupID 20
    dscl . -create "/Users/${AUC_USER}" NFSHomeDirectory "${AUC_USER_HOME}"
  fi

  createhomedir -c -u "${AUC_USER}" &>/dev/null || mkdir -p "${AUC_USER_HOME}"
  chown "${AUC_USER}":staff "${AUC_USER_HOME}"

  log.info "User '${AUC_USER}' created (UID ${next_uid})"
}
