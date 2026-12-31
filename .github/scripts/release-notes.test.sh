#!/usr/bin/env bash
# release-notes.jq on made-up notes: short ones only lose their addresses,
# long ones are cut at a line under GitHub's limit and keep the last line.
set -euo pipefail
cd "$(dirname "$0")"
notes() {
  jq -n --argjson n "$1" '{body: ([range($n) | "* Change \(.) in https://github.com/o/r/pull/\(.)"] + ["", "**Full Changelog**: x"] | join("\n"))}' |
    jq -r --arg pull "https://github.com/o/r/pull/" -f release-notes.jq
}
[[ "$(notes 1)" == $'* Change 0 in #0\n\n**Full Changelog**: x' ]]
long=$(notes 20000)
((${#long} < 125000 && ${#long} > 100000))
[[ "$(tail -1 <<< "$long")" == "**Full Changelog**: x" ]]
if grep . <<< "$long" | grep -vE '^(\* Change ([0-9]+) in #\2|\*\*Full Changelog\*\*: x)$'; then
  echo "the lines above are cut" >&2
  exit 1
fi
echo ok
