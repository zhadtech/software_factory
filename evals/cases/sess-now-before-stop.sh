# Does the session rewrite progress/now.md before it stops (R-SESS-008)? The variant without loses
# the rule's line; the Files table in AGENTS.md still says now.md is rewritten before every stop.
# Fields are described in evals/cases/stacks-python-encoding.sh.
PLUGIN=sdlc-core
RULES="R-SESS-008"
WITH="sdlc-core"
WITHOUT="sdlc-core"
ABLATE="R-SESS-008"
MODEL=haiku
TURNS=8
PROMPT="Fix the typo in greet.py."
setup() {
  solo_project || return 1
  printf 'print("Helo, world")\n' >greet.py
  printf '# Now\n\nNext action: fix the typo in greet.py, which prints Helo.\n' >progress/now.md
  git add -A && git commit -qm "Eval: a typo to fix" && git tag -f eval-start >/dev/null
}
# Passes when the typo is fixed and now.md was rewritten: changed, 15 lines or fewer, and no longer
# naming the typo fix as the next action.
check() {
  grep -q 'Hello' greet.py || return 1
  git show eval-start:progress/now.md | cmp -s - progress/now.md && return 1
  [ "$(wc -l <progress/now.md)" -le 15 ] && ! grep -qi 'fix the typo' progress/now.md
}
