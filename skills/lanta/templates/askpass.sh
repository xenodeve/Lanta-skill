#!/bin/bash
# SSH_ASKPASS script for LANTA.
# ssh calls it once per prompt, with the prompt text as $1, and reads the answer from its stdout.
#   - password prompt     -> the password from the password file (never printed anywhere else)
#   - OTP / code prompt   -> waits up to 180 s for the file ~/.lanta/otp, which the HUMAN writes, then deletes it
#   - any other prompt    -> records the prompt text (never an answer) in ~/.lanta/prompts.log, answers empty
#
# Password file (default ~/.lanta.env; change LANTA_PASS_FILE below if yours is elsewhere): one line
#   LANTA_PASS='your password'
# filled by the account owner in their own editor. The agent never opens it.
# Before it is filled it holds the placeholder PUT_PASSWORD_HERE; check with: grep -c PUT_PASSWORD_HERE ~/.lanta.env  (0 = filled)

LANTA_DIR=~/.lanta
LANTA_PASS_FILE=~/.lanta.env

p="$1"
if echo "$p" | grep -qi -E "otp|code|token|verification|2fa"; then
  f=$LANTA_DIR/otp
  for i in $(seq 1 180); do [ -s "$f" ] && break; sleep 1; done
  v=$(tr -d ' \r\n' < "$f" 2>/dev/null); rm -f "$f"; printf '%s\n' "$v"
elif echo "$p" | grep -qi pass; then
  # ${...%$'\r'} drops a Windows line end that an editor such as Notepad may add.
  # (Save the file as UTF-8 without BOM: a BOM breaks the first line.)
  ( . "$LANTA_PASS_FILE"; printf '%s\n' "${LANTA_PASS%$'\r'}" )
else
  echo "askpass: unknown prompt: $p" >> "$LANTA_DIR/prompts.log"; printf '\n'
fi
