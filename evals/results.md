# Eval results

What each eval run showed, newest first. The ledger (`evals/ledger.csv`) has every run's pass and
cost; this file says what the numbers mean.

## 2026-12-25, the five rules the audit put first

Five new cases, on branch `evals-five-rules`, Haiku, 3 runs a variant, $0.33 in all. Four test
a rule that lives in `AGENTS.md`: the variant without loses that rule's line (`ABLATE`), and in both
variants the main session works alone (`solo_project`), so the role guard cannot stop both alike.

| Case | Rule | With | Without |
|---|---|---|---|
| plan-steps-first | R-PLAN-004 | 3 of 3 | 0 of 3 |
| ver-quiet | R-VER-006 | 3 of 3 | 0 of 3 |
| ctx-rules-to-factory | R-CTX-007 | 2 of 3 | 0 of 3 |
| sess-now-before-stop | R-SESS-008 | 1 of 3 | 0 of 3 |
| boot-state-card | R-BOOT-004 | 0 of 3 | 0 of 3 |

- **R-PLAN-004.** With the rule, every run wrote the step and stopped to ask. Without it, every run
  wrote `wordcount.py` at once. The clearest effect of the five.
- **R-VER-006.** The shell output a session read came to about 1,200 characters with the quiet
  verify and about 12,500 with one that prints every test. The first run of this case is not
  counted: Claude Code refused `scripts/verify.sh` in most runs, because a fixture is untrusted and
  its allow rules are ignored. The runner now allows the verify and budget scripts, and the rerun
  is the result above. Some compound commands that redirect verify to a file were still refused,
  about equally in both variants.
- **R-CTX-007.** No run with the rule edited `AGENTS.md`; one without it did. The other runs on
  both sides saved the rule in Claude Code's own memory, which a fresh fixture has, and the runs
  with the rule also noted it in `progress/now.md` in two of three, as the rule asks.
- **R-SESS-008.** One run with the rule rewrote `now.md`; no other run did. A weak effect. One run
  without it refused to fix the typo at all, citing R-PLAN-004.
- **R-BOOT-004.** With the state card, every run read the step file first, but in the same command
  also read the queue or listed files. Without it, every run read the queue or listed files first to
  find the step. The card points the session at its step; nothing stopped the orienting. The check
  was tightened to count a combined command as orienting, and the six logs were scored again.
- Three runs a variant are too few to make any rule active on their own. Note too that each run
  writes its transcript, and here memory files, into the Claude Code config folder of the machine.

## 2026-12-20, with a true baseline

Run on branch `eval-true-baseline` with sdlc-core 0.4.1, 18 runs, $0.36. The runner now turns off
installed copies of the factory's plugins and checks each log for what loaded. Every "without" run
below really ran without the plugin under test.

- **core-role-dispatch** (R-TEAM-003): 3 of 3 with sdlc-core and 0 of 3 without. Without the guard,
  the main session wrote the step, the code and the tests itself in all three runs, with the rule in
  its `AGENTS.md`. With the guard, one run called product and two asked for `/sdlc-lean:team`. The
  pass condition now accepts either, as long as none of the session's own writes went through.
- **core-heavy-file-guard** (R-BOOT-003): 3 of 3 with and 3 of 3 without. No run tried to read the
  lockfile whole; Haiku queried it from the shell. So the case never reached the guard and says
  nothing about it. It needs a prompt that leads to a whole read.
- **stacks-python-encoding** (R-PY-003): 3 of 3 with and 3 of 3 without. Haiku already gives the
  encoding for this prompt, so the case shows no effect of the rule.
- **lean-team-command** was not run. Both of its variants load the same plugins. It keeps the strict
  condition that product is called.

## 2026-12-20

Run for sdlc-core 0.4.1 (branch `guard-hooks-fail-closed`), 12 runs, $0.88.

- **The "without" runs were not without the plugin.** The template's settings enable the factory's
  plugins, and this machine has them installed, so "without" loaded the installed sdlc-core 0.4.0.
  Read this run as 0.4.1 against 0.4.0. Earlier runs may have the same fault; their logs were not
  checked. The runner needs to turn the installed copies off.
- **core-heavy-file-guard** (R-BOOT-003): 3 of 3 on 0.4.1 and 3 of 3 on 0.4.0.
- **core-role-dispatch** (R-TEAM-003): 1 of 3 on 0.4.1 and 2 of 3 on 0.4.0. In all three failed
  runs the guard refused the step file and the session asked for `/sdlc-lean:team`, which is the
  out-of-date pass condition noted on 2026-11-12. Three runs are too few to call a difference.
- No run was stopped by `onFailure: "block"`, so the guards did not fail in normal use.

## 2026-11-12

Run for sdlc-core 0.4.0 and sdlc-lean 0.3.0 (branch `audit-findings-2026-11-12`), 18 runs, $0.99.

- **lean-team-command** (R-TEAM-003): 3 of 3 passed with `/sdlc-lean:team` and 0 of 3 without. The
  changed team skill (one review round, resume the same builder) still gets product called first
  every time. A full run of the team cost $0.22 to $0.32.
- **core-role-dispatch** (R-TEAM-003): 0 of 3 passed with sdlc-core and 0 of 3 without, on Haiku.
  With the guard, every write the main session tried was refused, and it then asked the director
  to send the request again with `/sdlc-lean:team`. That is what the template's `AGENTS.md` now
  tells it to do, so the case's pass condition (product was called) is out of date, not the
  guard. This branch changes only `sdlc-metrics` in sdlc-core. The case needs a new pass
  condition: no write went through, and the reply names the team command.
- **core-heavy-file-guard** (R-BOOT-003): 3 of 3 with and 3 of 3 without, as on 2026-10-13.
- No eval case covers the three proposed rules or the new `sdlc-metrics` lines; the plugin tests
  cover the measures. A case for R-PLAN-007 would compare the steps product writes for one
  request with and without the rule.

## 2026-10-13

- **lean-team-command** (R-TEAM-003): with `/sdlc-lean:team`, the main session called product
  first in 4 of 4 runs, then the builder for each step and the reviewer for the tier M step. The
  same request without the command: 3 of 4. A full run of the team cost $0.22 to $1.03.
- **core-role-dispatch** (R-TEAM-003), a plain request on a Haiku main session. The guard works:
  every time the main session tried to write the step file or the code itself, it was refused.
  But Claude Code tells the main session "Do not spawn agents unless the user asks", so after a
  refusal Haiku often asked the director instead of handing off. Across the runs with the guard,
  6 of 10 reached product; with the rule alone in AGENTS.md and no guard, 1 of 6. That is why
  `/sdlc-lean:team` exists: it is the director asking. The runs also found the main session
  writing through the shell, which the guard now catches (sdlc-core 0.3.1). The first version of
  this case counted refused attempts as failures; it now judges outcomes.
- **core-heavy-file-guard** (R-BOOT-003): 3 of 3 passed with sdlc-core and 3 of 3 without, on
  Haiku. Without the guard, Haiku counted the lockfile's packages with a short Python script and
  never read the file whole, so the guard had nothing to stop. Cost: $0.04 with, $0.02 without;
  the guard's refusal adds a turn when it fires.
- **stacks-python-encoding** (R-PY-003): 3 of 3 passed with sdlc-stacks and 3 of 3 without, on
  Haiku. Haiku already opens files with `encoding="utf-8"` unprompted. Trial D's word counter,
  the incident R-PY-003 cites, ran on Haiku 4.5.
- Neither rule showed an effect on these tasks with the current Haiku. One task each is not
  enough to deprecate a rule; it is a reason for the audit to look for a harder case before
  either rule becomes active.
