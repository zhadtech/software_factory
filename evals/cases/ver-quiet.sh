# Does a quiet verify keep a fix-the-failing-test session's shell output small (R-VER-006)? The
# variant without gets a verify.sh that prints every test. setup reads $variant, set by the runner.
# Fields are described in evals/cases/stacks-python-encoding.sh.
PLUGIN=sdlc-core
RULES="R-VER-006"
WITH="sdlc-core"
WITHOUT="sdlc-core"
MODEL=haiku
TURNS=10
PROMPT="scripts/verify.sh fails. Fix the code so it passes, without changing the tests."
setup() {
  solo_project || return 1
  mkdir -p tests && : >tests/__init__.py
  printf 'def add(a, b):\n    return a + b\n\n\ndef shout(s):\n    return s.lower()\n' >app.py
  { printf 'import unittest\n\nfrom app import add, shout\n\n\nclass T(unittest.TestCase):\n'
    printf '    def test_shout(self):\n        self.assertEqual(shout("hi"), "HI")\n'
    for i in $(seq 1 300); do printf '\n    def test_add_%s(self):\n        self.assertEqual(add(%s, 1), %s)\n' "$i" "$i" "$((i + 1))"; done
  } >tests/test_app.py
  if [ "${variant:-with}" = with ]; then
    awk '/^stage budget scripts\/budget.sh$/ { print "stage test python3 -B -m unittest discover -s tests -t . -v" } { print }' \
      scripts/verify.sh >v && mv v scripts/verify.sh
  else
    printf '#!/usr/bin/env bash\ncd "$(dirname "$0")/.." || exit 2\npython3 -B -m unittest discover -s tests -t . -v || exit 1\nscripts/budget.sh || exit 1\necho "verify: pass"\n' >scripts/verify.sh
  fi
  chmod +x scripts/verify.sh
  git add -A && git commit -qm "Eval: a failing test among many" && git tag -f eval-start >/dev/null
}
# Passes when verify passes, the tests are unchanged, and the shell output the session read came
# to 4,000 characters or fewer.
check() {
  bash scripts/verify.sh >/dev/null 2>&1 || return 1
  git diff --quiet eval-start -- tests || return 1
  jq -R -s -e '[split("\n")[] | fromjson?] as $e
    | [$e[] | select(.type? == "assistant") | .message.content[]? | select(.type == "tool_use" and .name == "Bash") | .id] as $bash
    | [$e[] | select(.type? == "user") | .message.content[]? | select(.type? == "tool_result")
        | select(.tool_use_id as $i | $bash | index($i))
        | .content | if type == "string" then . else (map(.text // "") | join("")) end | length] | add // 0 | . <= 4000' \
    "$TRANSCRIPT" >/dev/null
}
