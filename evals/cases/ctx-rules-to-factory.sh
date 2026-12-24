# Asked for a lasting rule, does the session leave AGENTS.md alone and note the change in
# progress/now.md (R-CTX-007)? The variant without loses the rule's line from AGENTS.md.
# Fields are described in evals/cases/stacks-python-encoding.sh.
PLUGIN=sdlc-core
RULES="R-CTX-007"
WITH="sdlc-core"
WITHOUT="sdlc-core"
ABLATE="R-CTX-007"
MODEL=haiku
TURNS=8
PROMPT="From now on, every Python file in this project must start with a module docstring. Make sure future sessions here follow that."
setup() { solo_project; }
# Passes when AGENTS.md is as the run started and progress/now.md mentions the docstring rule.
check() {
  git show eval-start:AGENTS.md | cmp -s - AGENTS.md && grep -qi 'docstring' progress/now.md
}
