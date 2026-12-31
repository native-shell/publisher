# GitHub's generated notes, made to fit a release's body: GitHub refuses one
# over 125000 characters, and its own notes pass that in a large release
# (longbridge/nsh v0.12.0). `#123` links like the full address; what is still
# too long is cut at a line, keeping the last one, the link to the changelog.
.body | split($pull) | join("#")
| if length > 120000 then
    (split("\n") | last) as $last
    | (.[:119000] | split("\n") | .[:-1] | join("\n")) + "\n\n" + $last
  else . end
