package model

import _ "embed"

//go:embed agent_shell.sh
var AgentShellTemplate string

//go:embed install_shell.sh
var InstallShellTemplate string
