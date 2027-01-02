#!/usr/bin/env zsh

# zsh_completion.zsh: press TAB in an interactive zsh and check the result
#
# Usage: zsh -f zsh_completion.zsh SETUP INPUT EXPECTED
#
#   SETUP     zsh code to install the completion function
#   INPUT     command line to type before pressing TAB
#   EXPECTED  string that should appear on the terminal after pressing TAB
#
# Exit successfully only if EXPECTED appears within the time limit.
#
# This file is public domain.

zmodload zsh/zpty || exit 2

typeset -i time_limit=10
typeset output chunk

# read the output of the inner zsh until the string $1 appears
wait_for() {
  typeset -i deadline=$((SECONDS + time_limit))
  output=""
  while (( SECONDS < deadline )); do
    while zpty -rt inner chunk 2>/dev/null; do output+=$chunk; done
    [[ $output == *"$1"* ]] && return 0
    sleep 0.1
  done
  return 1
}

# start the inner zsh without loading the startup files
zpty -b inner "TERM=dumb zsh -f -i"
zpty -w inner "PS1='' PS2=''; stty columns 200 rows 200; $1; print rea''dy"
if ! wait_for ready; then
  print -r -- "Failed to set up the inner zsh:"
  print -r -- "$output"
  exit 2
fi

zpty -n -w inner "$2"$'\t'
wait_for "$3"
typeset -i res=$?

print -r -- "$output"
zpty -d inner
exit $res
