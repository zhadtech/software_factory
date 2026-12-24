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

# solo_project — in the current folder, a project from the template in which the main session does
# the work itself: no handoff_agents, and no paragraph that sends role work to /sdlc-lean:team. Used
# by cases that test one rule, so the role guard does not stop both variants alike. Tags eval-start.
solo_project() {
  bash "$root/scripts/new-project.sh" . >/dev/null || return 1
  jq 'del(.handoff_agents)' .claude/sdlc.json >.claude/sdlc.json.new && mv .claude/sdlc.json.new .claude/sdlc.json
  awk '/^The director starts work for the roles/ { skip = 1 } skip && /^$/ { skip = 0; next } !skip' AGENTS.md >AGENTS.md.new &&
    mv AGENTS.md.new AGENTS.md
  ! grep -q 'sdlc-lean:team' AGENTS.md || return 1
  git add -A && git commit -qm "Eval: the main session works alone" && git tag -f eval-start >/dev/null
}

# ablate <rule id> ... — removes each rule's line from AGENTS.md, commits, and moves the eval-start
# tag there. Fails, changing nothing, if a rule has no line.
ablate() {
  local id
  for id in "$@"; do grep -q "^\*\*$id\.\*\*" AGENTS.md || return 1; done
  for id in "$@"; do sed "/^\*\*$id\.\*\*/d" AGENTS.md >AGENTS.md.new && mv AGENTS.md.new AGENTS.md; done
  git commit -qam "Eval: without $*" && git tag -f eval-start >/dev/null
}
