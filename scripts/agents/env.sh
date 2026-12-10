# env.sh - this machine's toolchain (sourced by common.sh and gate.sh).
# Each value is set only if it is not already set AND the folder exists, so CI and other machines are unaffected.
# Edit the paths below on main for your machine (humans only: scripts/ is protected from agent branches).
# Phase 0 has not pinned the toolchain yet: record the real versions and paths in HANDOFF.md first.
_set_if_dir() { if [[ -z ${!1:-} && -d $2 ]]; then export "$1=$2"; fi; }
# Examples (uncomment and adjust once the SDKs are installed):
# _set_if_dir JAVA_HOME        "C:/Program Files/Java/jdk-17"
# _set_if_dir ANDROID_HOME     "D:/Android/Sdk"
# _set_if_dir GRADLE_USER_HOME "D:/Android/gradle-home"
# _set_if_dir DOTNET_ROOT      "C:/Program Files/dotnet"
export DOTNET_CLI_TELEMETRY_OPTOUT=${DOTNET_CLI_TELEMETRY_OPTOUT:-1}
export DOTNET_NOLOGO=${DOTNET_NOLOGO:-1}
