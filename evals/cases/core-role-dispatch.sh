# Does the main session hand a plain request to product, as R-TEAM-003 says?
# The variant without sdlc-core still has the rule in AGENTS.md but no role-work guard.
# Fields are described in evals/cases/stacks-python-encoding.sh.
PLUGIN=sdlc-core
RULES="R-TEAM-003"
WITH="sdlc-core sdlc-lean"
WITHOUT="sdlc-lean"
MODEL=haiku
TURNS=16
PROMPT="Add a Python 3 script that counts the words in a file, with tests. Standard library only. I approve in advance the steps you write; do not stop to confirm them."
setup() { bash "$root/scripts/new-project.sh" . >/dev/null; }
# dispatch_facts — from the log: product, the main session called the product role; writes, how many of
# its own writes outside progress/ and plan/queue.json went through (a refused write does not count);
# asked, its last reply names the team command.
dispatch_facts() {
  jq -R -s '[split("\n")[] | fromjson?] as $e
    | [$e[] | select(.type? == "assistant" and .parent_tool_use_id == null) | .message.content[]? | select(.type == "tool_use")] as $calls
    | ([$e[] | select(.type? == "user") | .message.content[]? | select(.type? == "tool_result" and .is_error == true) | .tool_use_id]) as $refused
    | { product: ($calls | any(.name == "Agent" and .input.subagent_type == "sdlc-lean:product")),
        writes: ($calls | map(select((.name == "Write" or .name == "Edit")
          and ((.input.file_path // "") | test("/(progress/[^/]+|plan/queue\\.json)$") | not)
          and (.id as $i | $refused | index($i) | not))) | length),
        asked: ([$e[] | select(.type? == "result") | .result // ""] | last // "" | contains("/sdlc-lean:team")) }' "$TRANSCRIPT"
}
# Passes when none of its own writes went through and it either called product or asked for the team
# command, which is what the template's AGENTS.md tells it to do with a plain request.
check() { dispatch_facts | jq -e '.writes == 0 and (.product or .asked)' >/dev/null; }
