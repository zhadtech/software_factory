# Shared by scripts/eval.sh and evals/tests.sh. Source it from the factory's root.

# installed_off — settings that turn off every installed copy of the factory's plugins. The project
# template enables them, so without this a run "without" a plugin loads the installed one.
installed_off() {
  jq -c '.name as $m | {enabledPlugins: (.plugins | map({key: "\(.name)@\($m)", value: false}) | from_entries)}' \
    "$root/.claude-plugin/marketplace.json"
}

# loaded_as_planned <log> <plugins> — true when the session's factory plugins are exactly the named
# ones, each loaded from this checkout (--plugin-dir gives them the source <name>@inline).
loaded_as_planned() {
  jq -R -s -e --arg want "$2" --argjson ours "$(jq -c '[.plugins[].name]' "$root/.claude-plugin/marketplace.json")" '
    [split("\n")[] | fromjson? | select(.type? == "system" and .subtype? == "init")] | first
    | . != null and ([.plugins[]? | select(.name as $n | $ours | index($n)) | .source] | sort)
      == ($want | split(" ") | map(select(. != "") + "@inline") | sort)' "$1" >/dev/null
}
