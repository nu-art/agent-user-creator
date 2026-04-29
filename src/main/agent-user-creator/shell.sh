#!/bin/bash

# Installed into the calling developer's ~/.zshrc.
# Drops them into AUC_USER's shell in their current directory.
auc.shell.helper_body() {
  cat <<'FUNC'

# Start an isolated AI agent session in the current directory.
claude-session() {
  local dir="${1:-$PWD}"
  echo "→ Starting agent session as claude-dev in: ${dir}"
  sudo -u claude-dev zsh -l -c "cd $(printf '%q' "${dir}") && exec zsh"
}
FUNC
}

auc.shell.install_helper() {
  local caller_home="${1}"
  local rc_file="${caller_home}/.zshrc"
  local caller="${2}"

  if grep -q "claude-session" "${rc_file}" 2>/dev/null; then
    log.info "'claude-session' already present in ${rc_file}"
    return 0
  fi

  log.info "Installing 'claude-session' into ${rc_file}..."
  auc.shell.helper_body >> "${rc_file}"
  chown "${caller}" "${rc_file}"

  log.info "Run 'source ~/.zshrc' or open a new terminal to activate"
}
