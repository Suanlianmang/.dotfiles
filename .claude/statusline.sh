#!/bin/bash
cat >/dev/null

# Colors
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
ORANGE='\033[38;5;172m'
RESET='\033[0m'

# Caveman mode (from flag file written by caveman plugin)
CAVEMAN=""
caveman_flag="$HOME/.claude/.caveman-active"
if [ -f "$caveman_flag" ]; then
  caveman_mode=$(cat "$caveman_flag" 2>/dev/null)
  if [ "$caveman_mode" = "full" ] || [ -z "$caveman_mode" ]; then
    CAVEMAN="${ORANGE}[CAVEMAN]${RESET}"
  else
    CAVEMAN="${ORANGE}[CAVEMAN:$(echo "$caveman_mode" | tr '[:lower:]' '[:upper:]')]${RESET}"
  fi
fi

# Git
BRANCH=$(git branch --show-current 2>/dev/null)
if [ -z "$BRANCH" ]; then
  GIT="no git"
else
  DIRTY=$(git status --short 2>/dev/null)
  MODIFIED=$(echo "$DIRTY" | grep -c '^ M\|^M' || true)
  UNTRACKED=$(echo "$DIRTY" | grep -c '^??' || true)
  STATUS=""
  [ "$MODIFIED" -gt 0 ] && STATUS=" ${YELLOW}!$MODIFIED${RESET}"
  [ "$UNTRACKED" -gt 0 ] && STATUS="$STATUS ${CYAN}?$UNTRACKED${RESET}"
  GIT="${GREEN}⎇ $BRANCH${RESET}$STATUS"
fi

if [ -n "$CAVEMAN" ]; then
  printf "%b\n" "$CAVEMAN | $GIT"
else
  printf "%b\n" "$GIT"
fi
