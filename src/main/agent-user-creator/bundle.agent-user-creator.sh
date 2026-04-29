#!/bin/bash

## Bundle: agent-user-creator
## Description: Creates an isolated macOS user for AI agent (Claude Code) sessions.
##              The agent user can only see projects you explicitly share — your
##              credentials (~/.ssh, ~/.aws, etc.) remain invisible to it.
source <(curl -fsSL "https://github.com/nu-art/bash-tools/releases/latest/download/bundle.loader.sh") --sh-bundle lib.tools --sh-force

import "./user.sh"
import "./sudoers.sh"
import "./project.sh"
import "./credentials.sh"
import "./shell.sh"
import "./cli.sh"

log.debug "agent-user-creator received params: $*"
auc.run "$@"
