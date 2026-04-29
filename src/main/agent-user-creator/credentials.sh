#!/bin/bash

auc.credentials.api_key() {
  if sudo -u "${AUC_USER}" bash -c 'grep -q ANTHROPIC_API_KEY ~/.zshrc 2>/dev/null'; then
    log.info "ANTHROPIC_API_KEY already set for '${AUC_USER}'"
    return 0
  fi

  echo ""
  log.info "Enter the Anthropic API key for '${AUC_USER}' on this machine."
  log.info "Each developer uses their own key. Leave blank to set manually later."
  printf "  ANTHROPIC_API_KEY: "
  read -r -s api_key
  echo ""

  if [[ -z "${api_key}" ]]; then
    log.warning "Skipped. Set it later:"
    log.warning "  sudo -u ${AUC_USER} bash -c 'echo export ANTHROPIC_API_KEY=sk-... >> ~/.zshrc'"
    return 0
  fi

  sudo -u "${AUC_USER}" bash -c "echo 'export ANTHROPIC_API_KEY=${api_key}' >> ~/.zshrc"
  log.info "API key stored in ${AUC_USER_HOME}/.zshrc"
}

auc.credentials.git() {
  local caller="${1}"

  log.info "Configuring git identity for '${AUC_USER}'..."

  local git_name git_email
  git_name=$(sudo -u "${caller}"  git config --global user.name  2>/dev/null || true)
  git_email=$(sudo -u "${caller}" git config --global user.email 2>/dev/null || true)

  [[ -n "${git_name}" ]]  && sudo -u "${AUC_USER}" git config --global user.name  "${git_name}"
  [[ -n "${git_email}" ]] && sudo -u "${AUC_USER}" git config --global user.email "${git_email}"

  # HTTPS credential store — no SSH key required or exposed.
  sudo -u "${AUC_USER}" git config --global credential.helper store

  log.info "Git identity copied from '${caller}' → '${AUC_USER}'"
  log.info "Git token: create a limited-scope token (Contents: read/write, no admin),"
  log.info "then authenticate once with:"
  log.info "  sudo -u ${AUC_USER} git clone https://<token>@github.com/org/repo /tmp/auth-test && rm -rf /tmp/auth-test"
}
