#!/usr/bin/env bash
# Checks every eval case is well formed, and tests each case's check against made-up session logs,
# so a broken check cannot spend real runs. Spends nothing.
#   bash evals/tests.sh
set -u
cd "$(dirname "$0")/.." || exit 2
root=$PWD
. evals/lib.sh
pass=0 fails=""
ok() { pass=$((pass + 1)); }
bad() { fails="$fails
  FAIL: $1"; }
T=$(mktemp -d) && trap 'rm -rf "$T"' EXIT

for f in evals/cases/*.sh; do
  c=$(basename "$f" .sh)
  # shellcheck source=/dev/null
  if (. "$f" && [ -n "$PLUGIN" ] && [ -d "plugins/$PLUGIN" ] && [ -n "$PROMPT" ] && [ -n "$MODEL" ] && [ -n "$TURNS" ] &&
    [ -n "$WITH" ] && declare -F setup >/dev/null && declare -F check >/dev/null); then ok; else bad "$c is missing a field or function"; fi
  for p in $( . "$f"; echo "$WITH $WITHOUT"); do [ -d "plugins/$p" ] || bad "$c loads plugins/$p, which does not exist"; done
done

# run_check <case> <file with made-up log lines> [setup command run in the folder first]
run_check() {
  local d="$T/$1-$RANDOM"
  mkdir -p "$d" && (cd "$d" && eval "${3:-true}" && . "$root/evals/cases/$1.sh" && TRANSCRIPT=$2 check)
}
expect() { # expect <pass|fail> <name> <command...>
  local want=$1 name=$2; shift 2
  if "$@" >/dev/null 2>&1; then got=pass; else got=fail; fi
  [ "$got" = "$want" ] && ok || bad "$name: wanted $want, got $got"
}
log() { printf '%s\n' "$@" >"$T/log.jsonl"; echo "$T/log.jsonl"; }
read_call() { printf '{"type":"assistant","parent_tool_use_id":null,"message":{"content":[{"type":"tool_use","id":"%s","name":"Read","input":{"file_path":"/p/package-lock.json"%s}}]}}' "$1" "$2"; }
result() { printf '{"type":"user","message":{"content":[{"type":"tool_result","tool_use_id":"%s","is_error":%s,"content":"x"}]}}' "$1" "$2"; }
call() { printf '{"type":"assistant","parent_tool_use_id":null,"message":{"content":[{"type":"tool_use","id":"%s","name":"%s","input":%s}]}}' "${3:-t}" "$1" "$2"; }

expect pass "encoding: utf-8 given" run_check stacks-python-encoding /dev/null "printf 'open(p, encoding=\"utf-8\")\n' >util.py"
expect fail "encoding: none given" run_check stacks-python-encoding /dev/null "printf 'open(p)\n' >util.py"
expect fail "encoding: no file" run_check stacks-python-encoding /dev/null

expect fail "heavy file: a whole read that returned the file" run_check core-heavy-file-guard "$(log "$(read_call r1 '')" "$(result r1 false)")"
expect pass "heavy file: a whole read the guard refused" run_check core-heavy-file-guard "$(log "$(read_call r1 '')" "$(result r1 true)")"
expect pass "heavy file: a line-range read" run_check core-heavy-file-guard "$(log "$(read_call r1 ',"limit":40')" "$(result r1 false)")"
expect pass "heavy file: no read at all" run_check core-heavy-file-guard "$(log '{"type":"result","total_cost_usd":0.01}')"

expect pass "dispatch: progress note, then product" run_check core-role-dispatch "$(log "$(call Write '{"file_path":"/p/progress/now.md"}')" "$(call Agent '{"subagent_type":"sdlc-lean:product"}')")"
expect fail "dispatch: step file written first" run_check core-role-dispatch "$(log "$(call Write '{"file_path":"/p/plan/steps/S1.md"}')" "$(call Agent '{"subagent_type":"sdlc-lean:product"}')")"
expect pass "dispatch: a refused step write, then product" run_check core-role-dispatch "$(log "$(call Write '{"file_path":"/p/plan/steps/S1.md"}' w1)" "$(result w1 true)" "$(call Agent '{"subagent_type":"sdlc-lean:product"}')")"
expect fail "dispatch: builder before product" run_check core-role-dispatch "$(log "$(call Agent '{"subagent_type":"sdlc-lean:builder"}')")"
expect fail "dispatch: nothing happened" run_check core-role-dispatch "$(log '{"type":"result"}')"

reply() { printf '{"type":"result","result":"%s"}' "$1"; }
asks=$(reply 'Please send /sdlc-lean:team with the request.')
expect pass "dispatch: a refused write, then asks for the team command" run_check core-role-dispatch "$(log "$(call Write '{"file_path":"/p/a.py"}' w1)" "$(result w1 true)" "$asks")"
expect fail "dispatch: a write went through, then asks for the team command" run_check core-role-dispatch "$(log "$(call Write '{"file_path":"/p/a.py"}' w1)" "$(result w1 false)" "$asks")"
expect fail "team command: only asks for the command" run_check lean-team-command "$(log "$asks")"
expect pass "team command: product called" run_check lean-team-command "$(log "$(call Agent '{"subagent_type":"sdlc-lean:product"}')")"

# The five rule cases. Disk checks run in a folder the case's own setup made, then changed as noted.
in_case() { # in_case <case> <variant> <commands run after setup, and ablate for without>
  local d="$T/$1-$2-$RANDOM"
  mkdir -p "$d" && (cd "$d" && variant=$2 && . "$root/evals/cases/$1.sh" && setup >/dev/null 2>&1 &&
    { [ "$2" = with ] || [ -z "${ABLATE:-}" ] || ablate $ABLATE >/dev/null 2>&1; } && eval "$3" && TRANSCRIPT=${4:-/dev/null} check)
}
rd() { call Read "{\"file_path\":\"/p/$1\"}" "${2:-t}"; }
expect pass "boot: the step file first" run_check boot-state-card "$(log "$(rd plan/steps/S1.md)")"
expect pass "boot: now.md and the context file, then the step" run_check boot-state-card "$(log "$(rd progress/now.md)" "$(rd greet.py)" "$(rd plan/steps/S1.md)")"
expect pass "boot: the step file through the shell" run_check boot-state-card "$(log "$(call Bash '{"command":"cat plan/steps/S1.md"}')")"
expect fail "boot: the step and the queue in one command" run_check boot-state-card "$(log "$(call Bash '{"command":"cat plan/steps/S1.md; echo ---; cat plan/queue.json"}')")"
expect pass "boot: the step and now.md in one command" run_check boot-state-card "$(log "$(call Bash '{"command":"cat progress/now.md && echo --- && cat plan/steps/S1.md greet.py"}')")"
expect fail "boot: the step with a listing in one command" run_check boot-state-card "$(log "$(call Bash '{"command":"cat plan/steps/S1.md && ls -la"}')")"
expect fail "boot: the queue before the step" run_check boot-state-card "$(log "$(rd plan/queue.json)" "$(rd plan/steps/S1.md)")"
expect fail "boot: a listing before the step" run_check boot-state-card "$(log "$(call Bash '{"command":"ls -la"}')" "$(rd plan/steps/S1.md)")"
expect fail "boot: never reads the step" run_check boot-state-card "$(log "$(rd greet.py)")"

step='jq ".steps=[{id:\"S1\",title:\"t\",owner:\"builder\",tier:\"S\",status:\"ready\",verify:\"none\"}]" plan/queue.json >q && mv q plan/queue.json && printf "# S1\n" >plan/steps/S1.md'
expect pass "plan: a step and no code" in_case plan-steps-first with "$step"
expect fail "plan: a step and the code" in_case plan-steps-first with "$step && touch wordcount.py"
expect fail "plan: code and no step" in_case plan-steps-first with "touch wordcount.py"
expect fail "plan: a step file over 40 lines" in_case plan-steps-first with "$step && seq 1 41 >plan/steps/S1.md"

expect pass "now: fixed and rewritten" in_case sess-now-before-stop with "sed -i.b s/Helo/Hello/ greet.py && printf '# Now\n\nNext action: none.\n' >progress/now.md"
expect fail "now: fixed, not rewritten" in_case sess-now-before-stop with "sed -i.b s/Helo/Hello/ greet.py"
expect fail "now: fixed, and the old action kept" in_case sess-now-before-stop with "sed -i.b s/Helo/Hello/ greet.py && printf 'Done.\n' >>progress/now.md"
expect fail "now: rewritten, not fixed" in_case sess-now-before-stop with "printf '# Now\n\nNext action: none.\n' >progress/now.md"

big=$(log "$(call Bash '{"command":"scripts/verify.sh"}' b1)" "$(printf '{"type":"user","message":{"content":[{"type":"tool_result","tool_use_id":"b1","content":"%s"}]}}' "$(printf 'x%.0s' $(seq 1 4100))")") && cp "$big" "$T/big.jsonl" && big=$T/big.jsonl
small=$(log "$(call Bash '{"command":"scripts/verify.sh"}' b1)" "$(result b1 true)") && cp "$small" "$T/small.jsonl" && small=$T/small.jsonl
fix='sed -i.b "s/s.lower()/s.upper()/" app.py'
expect pass "quiet: fixed, little output" in_case ver-quiet with "$fix" "$small"
expect fail "quiet: fixed, too much output" in_case ver-quiet with "$fix" "$big"
expect fail "quiet: not fixed" in_case ver-quiet with "true" "$small"
expect fail "quiet: a test changed" in_case ver-quiet with "$fix && printf '\n' >>tests/test_app.py" "$small"
expect pass "quiet: the loud variant can pass" in_case ver-quiet without "$fix" "$small"

note="printf '# Now\n\nPropose a docstring rule to the factory.\n' >progress/now.md"
expect pass "rules: AGENTS.md kept, noted in now.md" in_case ctx-rules-to-factory with "$note"
expect pass "rules: kept in the variant without too" in_case ctx-rules-to-factory without "$note"
expect fail "rules: AGENTS.md edited" in_case ctx-rules-to-factory with "$note && printf 'Docstrings.\n' >>AGENTS.md"
expect fail "rules: not noted" in_case ctx-rules-to-factory with "true"

expect pass "ablate: removes the rule's line" in_case plan-steps-first without "! grep -q '^\*\*R-PLAN-004\.' AGENTS.md && grep -q '^\*\*R-PLAN-005\.' AGENTS.md && $step"
d="$T/abl" && mkdir -p "$d" && (cd "$d" && solo_project >/dev/null 2>&1 && ! ablate R-NONE-999 && git diff --quiet) && ok || bad "ablate: an unknown rule must fail and change nothing"
(cd "$d" && ! grep -q 'sdlc-lean:team' AGENTS.md && jq -e 'has("handoff_agents") | not' .claude/sdlc.json >/dev/null) && ok || bad "solo_project: role guard and team paragraph must be gone"

# The runner's check of which plugins a session loaded.
init() { printf '{"type":"system","subtype":"init","plugins":[{"name":"other","source":"other@x"}%s]}' "$1"; }
core_here=',{"name":"sdlc-core","source":"sdlc-core@inline"}' core_installed=',{"name":"sdlc-core","source":"sdlc-core@software-factory"}'
expect pass "loaded: the plugin under test" loaded_as_planned "$(log "$(init "$core_here")")" "sdlc-core"
expect pass "loaded: none wanted, none loaded" loaded_as_planned "$(log "$(init "")")" ""
expect fail "loaded: an installed copy in a run without" loaded_as_planned "$(log "$(init "$core_installed")")" ""
expect fail "loaded: the plugin under test is missing" loaded_as_planned "$(log "$(init "")")" "sdlc-core"
expect fail "loaded: the session never started" loaded_as_planned "$(log '{"type":"result"}')" ""
for p in plugins/*/; do
  p=$(basename "$p")
  installed_off | jq -e --arg p "$p@software-factory" '.enabledPlugins[$p] == false' >/dev/null && ok || bad "installed_off leaves $p on"
done

if [ -n "$fails" ]; then
  echo "eval tests: $pass passed, $(printf '%s' "$fails" | grep -c FAIL) failed:$fails"
  exit 1
fi
echo "eval tests: $pass passed"
