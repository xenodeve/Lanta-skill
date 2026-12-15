#!/bin/bash
# LANTA helper: one persistent ssh shell for a whole session (the human types the OTP once),
# commands appended to a file, output read back up to an end marker.
#
# Usage:
#   lanta.sh connect                  start the shell in the background; then the human writes the OTP into ~/.lanta/otp
#   lanta.sh run '<commands>' [secs]  run commands on LANTA, print their output, wait at most secs (default 120)
#   lanta.sh status                   connected / not connected
#   lanta.sh close                    end the remote shell
#
# Needs: askpass.sh next to it in ~/.lanta, an ssh config entry "Host lanta" (see ssh_config.example),
# and the password file named in askpass.sh. Built for Git Bash on Windows, where ssh ControlMaster does not work;
# it also runs on macOS and Linux.
# Never run long work in the foreground with `run`: it keeps the one shell busy. Use sbatch, or nohup ... & and poll.

D=~/.lanta; cd "$D" || exit 1
case "$1" in
  connect)
    if [ -f pid ] && kill -0 "$(cat pid)" 2>/dev/null; then echo "already connected (pid $(cat pid))"; exit 0; fi
    : > cmds; : > out.log; rm -f otp          # a stale OTP file would answer the login with a wrong code
    ( SSH_ASKPASS=$D/askpass.sh SSH_ASKPASS_REQUIRE=force ssh -T -o BatchMode=no \
        -o PreferredAuthentications=keyboard-interactive,password lanta 'bash -s' < <(tail -f cmds) > out.log 2>&1
      echo "LANTA_SSH_EXITED rc=$?" >> out.log ) &
    echo $! > pid
    echo "ssh started; waiting up to 3 minutes for the OTP in $D/otp (in Claude Code the researcher types: ! echo <OTP> > ~/.lanta/otp)";;
  run)
    m="LANTA_END_$(date +%s)_${RANDOM}${RANDOM}"; n=$(wc -l < out.log); t=${3:-120}   # unique marker (no %N: macOS date lacks it)
    printf '%s\necho %s rc=$?\n' "$2" "$m" >> cmds
    for i in $(seq 1 "$t"); do grep -q -E "$m|LANTA_SSH_EXITED" out.log && break; sleep 1; done
    tail -n +$((n+1)) out.log
    grep -q "$m" out.log || { echo "lanta.sh: no end marker after ${t}s (still running, or the connection dropped)"; exit 1; };;
  status)
    if [ -f pid ] && kill -0 "$(cat pid)" 2>/dev/null && ! grep -q LANTA_SSH_EXITED out.log; then echo connected; else echo "not connected"; fi;;
  close)
    echo exit >> cmds; sleep 2; [ -f pid ] && kill "$(cat pid)" 2>/dev/null; rm -f pid; echo closed;;
  *) echo "usage: lanta.sh connect|run '<cmd>' [timeout]|status|close"; exit 2;;
esac
