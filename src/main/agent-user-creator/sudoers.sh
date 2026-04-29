#!/bin/bash

AUC_SUDOERS_FILE="/etc/sudoers.d/agent-user-creator"

auc.sudoers.configure() {
  local caller="${1}"

  if [[ -f "${AUC_SUDOERS_FILE}" ]] && grep -qF "${caller}" "${AUC_SUDOERS_FILE}" 2>/dev/null; then
    log.info "Sudoers already configured for '${caller}' → '${AUC_USER}'"
    return 0
  fi

  log.info "Configuring passwordless sudo: '${caller}' → '${AUC_USER}'..."

  echo "${caller} ALL=(${AUC_USER}) NOPASSWD: ALL" >> "${AUC_SUDOERS_FILE}"
  chmod 440 "${AUC_SUDOERS_FILE}"

  # Validate before leaving in place.
  if ! visudo -c -f "${AUC_SUDOERS_FILE}" &>/dev/null; then
    rm -f "${AUC_SUDOERS_FILE}"
    error.throw "sudoers syntax error — file removed. Re-run setup."
  fi

  log.info "Sudoers configured: '${caller}' can switch to '${AUC_USER}' without a password"
}
