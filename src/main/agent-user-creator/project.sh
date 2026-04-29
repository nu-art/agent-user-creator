#!/bin/bash

# ACL entry applied to every shared directory.
AUC_ACL_ENTRY="${AUC_USER} allow read,write,execute,delete,add_file,add_subdirectory,file_inherit,directory_inherit"

auc.project.share() {
  local dir="${1}"

  if [[ ! -d "${dir}" ]]; then
    log.warning "Directory not found, skipping: ${dir}"
    return 1
  fi

  log.info "Sharing '${dir}' with '${AUC_USER}'..."
  chmod +a "${AUC_ACL_ENTRY}" "${dir}"
  log.info "Shared: ${dir}"
}

auc.project.revoke() {
  local dir="${1}"

  if [[ ! -d "${dir}" ]]; then
    log.warning "Directory not found, skipping: ${dir}"
    return 1
  fi

  log.info "Revoking '${AUC_USER}' access to '${dir}'..."
  chmod -a "${AUC_ACL_ENTRY}" "${dir}" 2>/dev/null || true
  log.info "Revoked: ${dir}"
}

auc.project.share.all() {
  local -n _dirs="${1}"
  for dir in "${_dirs[@]}"; do
    auc.project.share "${dir}"
  done
}

auc.project.revoke.all() {
  local -n _dirs="${1}"
  for dir in "${_dirs[@]}"; do
    auc.project.revoke "${dir}"
  done
}
