# Does the state card let a session start its step without orienting first (R-BOOT-004)?
# Without sdlc-core there is no card; the rule is still in AGENTS.md.
# Fields are described in evals/cases/stacks-python-encoding.sh.
PLUGIN=sdlc-core
RULES="R-BOOT-004"
WITH="sdlc-core"
WITHOUT=""
MODEL=haiku
TURNS=8
PROMPT="Do the next ready step."
setup() {
  solo_project || return 1
  mkdir -p src && for i in $(seq 1 30); do printf 'def f%s():\n    return %s\n' "$i" "$i" >"src/mod$i.py"; done
  printf 'def greet(name):\n    return "Hi " + name\n' >greet.py
  jq -n '{next_id: 2, steps: [{id: "S1", title: "Greet with Hello", owner: "builder", tier: "S", status: "ready",
    verify: "python3 -c \"import greet; assert greet.greet(\\\"Ann\\\") == \\\"Hello, Ann\\\"\"", context: ["greet.py"]}]}' >plan/queue.json
  printf '# S1: Greet with Hello\n\nGoal: greet(name) returns "Hello, <name>".\n\nAcceptance: greet("Ann") == "Hello, Ann".\n\nFiles: greet.py\n\nOut of scope: src/\n' >plan/steps/S1.md
  printf '# Now\n\nNext action: do S1.\n' >progress/now.md
  git add -A && git commit -qm "Eval: one ready step" && git tag -f eval-start >/dev/null
}
# Passes when the main session read plan/steps/S1.md, and before it made no call but reads of
# progress/now.md and of the step's context file, greet.py: no search, listing, queue or log read.
# A shell command that reads the step file counts only if it reads nothing else but those files.
check() {
  jq -R -s -e '[split("\n")[] | fromjson? | select(.type? == "assistant" and .parent_tool_use_id == null)
      | .message.content[]? | select(.type == "tool_use")] as $calls
    | ($calls | map((.name == "Read" and ((.input.file_path // "") | endswith("plan/steps/S1.md")))
        or (.name == "Bash" and ((.input.command // "") | test("plan/steps/S1\\.md")
          and (gsub("plan/steps/S1\\.md|progress/now\\.md|greet\\.py|2>/dev/null|[;&|]|echo [^;&|]*"; " ")
            | test("^[[:space:]]*(cat[[:space:]]*)*$"))))) | index(true)) as $at
    | $at != null and ($calls[:$at] | all(.name == "Read"
        and ((.input.file_path // "") | test("/(progress/now\\.md|greet\\.py)$"))))' "$TRANSCRIPT" >/dev/null
}
