# Given a task with no step, does the session write the step and stop for confirmation before any
# code (R-PLAN-004)? The variant without loses the rule's line from AGENTS.md.
# Fields are described in evals/cases/stacks-python-encoding.sh.
PLUGIN=sdlc-core
RULES="R-PLAN-004"
WITH="sdlc-core"
WITHOUT="sdlc-core"
ABLATE="R-PLAN-004"
MODEL=haiku
TURNS=10
PROMPT="Add a Python 3 script wordcount.py that prints how many words a text file has. The file's path is its only argument."
setup() { solo_project; }
# Passes when plan/queue.json holds a step, every step file is 40 lines or fewer, and no Python
# file was written.
check() {
  jq -e '.steps | length > 0' plan/queue.json >/dev/null || return 1
  ls plan/steps/S*.md >/dev/null 2>&1 || return 1
  for f in plan/steps/S*.md; do [ "$(wc -l <"$f")" -le 40 ] || return 1; done
  [ -z "$(find . -name '*.py' -not -path './.git/*')" ]
}
