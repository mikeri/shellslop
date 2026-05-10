#!/bin/sh

# ShellSlop - AI slop directly in your shell!
# Requires: curl, jq

# Config via env vars:
#   SHELLSLOP_API_URL   - OpenAI-compatible API base URL
#   SHELLSLOP_API_KEY   - API key
#   SHELLSLOP_MODEL     - model name

SYSTEM='Based on the following user description, generate a corresponding shell command. Focus solely on interpreting the requirements and translating them into a single, executable shell command. Ensure accuracy and relevance to the user description. The output should be a valid shell command that directly aligns with the user intent, ready for execution in a command-line environment. Do not output anything except for the command. No code block, no English explanation, no newlines, and no start/end tags.'

if [ ! -t 0 ]; then
  read -r prompt
fi
if [ -z "$prompt" ]; then
  saved_tty=$(stty -g </dev/tty)
  stty sane </dev/tty
  printf '\n> %s' "${SHELLSLOP_PROMPT}" >/dev/tty
  read -r prompt </dev/tty
  stty "$saved_tty" </dev/tty
  prompt="${SHELLSLOP_PROMPT}${prompt}"
fi

[ -z "$prompt" ] && exit 1

payload=$(jq -nc --arg model "$SHELLSLOP_MODEL" --arg system "$SYSTEM" --arg prompt "$prompt" \
  '{model:$model,messages:[{role:"system",content:$system},{role:"user",content:$prompt}]}')

curl -sS "${SHELLSLOP_API_URL}/chat/completions" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${SHELLSLOP_API_KEY}" \
  -d "$payload" | jq -jr '.choices[0].message.content'
