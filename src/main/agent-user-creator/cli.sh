#!/bin/bash

AUC_COMMAND=""
AUC_PROJECTS=()

auc.print_help() {
  echo ""
  echo "agent-user-creator — creates an isolated macOS user for AI agent sessions"
  echo ""
  echo "Commands:"
  echo "  setup   [--project <dir> ...]   First-time setup: create user, configure sudo,"
  echo "                                  install shell helper, prompt for credentials."
  echo "                                  Optionally share one or more project directories."
  echo ""
  echo "  share   --project <dir> [...]   Share additional project directories with the"
  echo "                                  agent user. Run after setup, as many times as needed."
  echo ""
  echo "  revoke  --project <dir> [...]   Remove the agent user's access to a project."
  echo ""
  echo "Options:"
  echo "  --project <dir>, -p <dir>       Project directory to share or revoke (repeatable)"
  echo "  --help,          -h             Show this help"
  echo ""
  echo "Examples:"
  echo "  sudo agent-user-creator setup --project ~/dev/my-project"
  echo "  sudo agent-user-creator share  --project ~/dev/another-project"
  echo "  sudo agent-user-creator revoke --project ~/dev/old-project"
  echo ""
}

auc.parse_args() {
  while [[ $# -gt 0 ]]; do
    case "${1}" in
      setup|share|revoke)
        AUC_COMMAND="${1}"
        shift ;;
      --project|-p)
        AUC_PROJECTS+=("${2}")
        shift 2 ;;
      --help|-h)
        auc.print_help
        exit 0 ;;
      *)
        shift ;;
    esac
  done
}

auc.run() {
  [[ $EUID -eq 0 ]] || error.throw "Run with sudo: sudo agent-user-creator <command>"

  auc.parse_args "$@"

  local caller="${SUDO_USER:-$USER}"
  local caller_home
  caller_home="$(eval echo "~${caller}")"

  case "${AUC_COMMAND}" in
    setup)
      auc.user.create
      auc.sudoers.configure "${caller}"
      auc.shell.install_helper "${caller_home}" "${caller}"
      auc.credentials.api_key
      auc.credentials.git "${caller}"
      auc.project.share.all AUC_PROJECTS
      auc.run.summary
      ;;

    share)
      [[ ${#AUC_PROJECTS[@]} -gt 0 ]] || error.throw "Specify at least one --project <dir>"
      auc.user.exists || error.throw "'${AUC_USER}' not found — run 'setup' first"
      auc.project.share.all AUC_PROJECTS
      ;;

    revoke)
      [[ ${#AUC_PROJECTS[@]} -gt 0 ]] || error.throw "Specify at least one --project <dir>"
      auc.project.revoke.all AUC_PROJECTS
      ;;

    *)
      auc.print_help
      exit 0
      ;;
  esac
}

auc.run.summary() {
  echo ""
  echo "┌──────────────────────────────────────────────────────────┐"
  echo "│  ${AUC_USER} is ready                                    │"
  echo "└──────────────────────────────────────────────────────────┘"
  echo ""
  echo "  Start a session (from any shared project directory):"
  echo "    claude-session"
  echo ""
  echo "  Share a new project:"
  echo "    sudo agent-user-creator share --project /path/to/project"
  echo ""
  echo "  What '${AUC_USER}' cannot see:"
  echo "    ~/.ssh  ~/.aws  ~/.config  ~/Documents  (your home dir)"
  echo ""
  echo "  Activate the shell helper if not already done:"
  echo "    source ~/.zshrc"
  echo ""
}
