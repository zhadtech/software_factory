# Intel digest

What the weekly scout found, newest week first. Each week links to its inbox file and its pull
request. The scout keeps the twelve newest weeks. Written by `intel/scout.md`.

## Week of 2026-12-22

Claude Code moved from 2.1.347 to 2.1.355, and on 2026-12-21 the platform launched Claude Opus 5.6 and Claude Sonnet 5.6, which the `opus` and `sonnet` aliases now follow on most plans, at medium effort to start. The five lean roles use only those aliases, so every project's roles now run on 5.6, and the next audit should check eval results and budget use against the earlier months. The change that matters most for new projects is in 2.1.349: a project that sets `extraKnownMarketplaces` no longer gets plugins fetched from its own `enabledPlugins`, and the template does exactly that, so the director should decide how new projects install the three plugins. Version 2.1.353 lets user settings switch off a project's hooks, and background Bash commands now reach `PostToolUse` hooks with little or no output. The blog and platform notes had nothing else that a factory file names, and the monthly sources are not due until 2027-01-04.

- Added pool tips P171 (install project plugins on purpose), P172 (check user settings for `disableAllHooks`) and P173 (strict rules stay out of auto memory).
- Flagged for the next audit: `plugins/sdlc-lean/agents/*.md` and the eval ledger against the move of `opus` and `sonnet` to 5.6; `plugins/sdlc-core/scripts/trim-output.sh` against empty output from backgrounded commands.
- Question for the director: should `templates/project/.claude/settings.json` or `scripts/new-project.sh` run `claude plugin install` for the three plugins, now that 2.1.349 no longer does it from `enabledPlugins`? Recommended: add the install commands to the first-run steps. It blocks nothing today.
- Inbox: `intel/inbox/2026-12-23.md`.

## Week of 2026-12-15

Claude Code moved from 2.1.339 to 2.1.347, and the platform notes brought no new model or retirement. The change that matters most for the factory is in 2.1.345 and 2.1.346: auto mode now checks Claude's edits to scripts that `PreToolUse` hooks run and ignores approvals from hooks of skills, commands and agents, so the next audit should confirm the main-branch guard script is still protected and that no factory hook relies on such an approval. Version 2.1.346 also reverses last week's warning: `claude plugin validate` reports files in `bin/` as a note again, so `--strict` no longer fails on sdlc-core. Hooks now receive the model name and context window size. The breaking Bash allow-rule changes in 2.1.347 do not touch the template, which allows no `rm` or `sed` rules, and the blog and monthly sources had nothing new.

- Added pool tips P169 (validate treats `bin/` as a note again, reversing P166) and P170 (hooks receive `model` and `context_window_size`).
- Flagged for the next audit: `.claude/hooks/guard-main.sh` and `plugins/sdlc-core/hooks/hooks.json` against the 2.1.345 and 2.1.346 auto mode changes.
- Inbox: `intel/inbox/2026-12-15.md`.

## Week of 2026-12-08

Claude Code moved from 2.1.333 to 2.1.339, and the platform notes brought no new model or retirement. The change that touches the factory most directly is in 2.1.336: `claude plugin validate` now warns about files in a plugin's `bin/` folder and `--strict` fails on them, and sdlc-core keeps four commands there. Unattended runs also changed: since 2.1.337 a `claude -p` run ends with an error when auto mode cannot check an action, which could affect scheduled runs such as this one unless the opt-out is set. Version 2.1.339 fixed Stop hooks receiving an earlier turn's reply, so the next audit should check the handoff check and the output trimmer. The monthly docs index was read and shows no removed page, but the hooks reference itself was not opened and the stack-docs source was not read this run.

- Added pool tips P166 (validate warns on `bin/`), P167 (`Interrupt` hook event) and P168 (unattended runs end with an error on unchecked actions).
- Flagged for the next audit: `plugins/sdlc-core/scripts/check-handoff.sh` and `trim-output.sh` against the 2.1.334 and 2.1.339 hook fixes; every hook event and field sdlc-core uses against the hooks reference page.
- Inbox: `intel/inbox/2026-12-08.md`.

## Week of 2026-12-01

Claude Code moved from 2.1.331 to 2.1.333, and on 2026-11-30 the platform retired Claude Sonnet 4.5 and removed fast mode for Claude Opus 4.8. A search found no file in the factory that pins either model, but the next audit should confirm the five lean roles and the template use only aliases. Version 2.1.332 added a `PreSkillShellCommand` hook event that can refuse a skill's inline shell commands, though machines on 2.1.331 or older open a dialog if a settings file names it. Version 2.1.333 added a `Runs` list to `claude plugin validate` and fixed several hook-output freezes that do not affect any factory hook. The engineering blog has one new post, on moving the Messages API to Rust, which no rule cites. The monthly sources are not due until 2026-12-07.

- Added pool tips P164 (`PreSkillShellCommand` hook event) and P165 (`Runs` list in `claude plugin validate`).
- Flagged for the next audit: the lean roles and template for pinned Sonnet 4.5 or Opus 4.8 model IDs.
- Inbox: `intel/inbox/2026-12-01.md`.

## Week of 2026-11-24

Claude Code moved from 2.1.326 to 2.1.331, and the platform notes brought no new model; Claude Opus 4.5 is deprecated, with retirement on 2027-01-22, but no factory file pins it. The change that matters for the guards is that in Code Mode a `PreToolUse` hook that errors no longer refuses the call unless it sets `"onFailure": "block"`, so the factory's guard hooks should carry that setting on every machine. Version 2.1.331 also fixed Stop and SubagentStop hooks missing the last reply, so the next audit should check the handoff check, and it added `optionalDependencies` to plugin manifests. Managed marketplaces will auto-update by default from 2026-11-30, which does not affect the template. The engineering blog's 2026-11-13 safety-evaluation post still has no summary and was not opened.

- Added pool tips P162 (`onFailure: "block"` for guard hooks in Code Mode) and P163 (`optionalDependencies` in plugin manifests).
- Flagged for the next audit: the handoff check in plugins/sdlc-core (`check-handoff.sh`) against the SubagentStop transcript fix.
- Inbox: `intel/inbox/2026-11-24.md`.

## Week of 2026-11-17

Claude Code moved from 2.1.322 to 2.1.326, and the platform notes brought no new model or retirement. Version 2.1.323 is the one that matters: it closed more gaps in deny rules and Bash permission checks, so the next audit should test the main-branch guard and the template's deny rules against them and confirm every machine is current. It also made scheduled tasks ask before running a skill that has hooks, which could stall the scout and the audit unless the skill is allowed, and it let a plugin state which Claude Code versions it needs. The engineering blog's 2026-11-06 memory post was read from its index summary only, and the 2026-11-13 safety-evaluation post has no summary there.

- Added pool tips P160 (`engines["claude-code"]` in plugin.json) and P161 (`Skill(name)` allow rule for unattended scheduled runs).
- Flagged for the next audit: `.claude/hooks/guard-main.sh` and the template's deny rules against the 2.1.323 permission fixes.
- Inbox: `intel/inbox/2026-11-17.md`.

## Week of 2026-11-10

Anthropic released Claude Fable 5.2 on 2026-11-09 and Claude Mythos 5.2 for verified organizations; Claude Code moved from 2.1.317 to 2.1.322 and made Fable 5.2 its default Fable model. The lean roles use the `opus` and `sonnet` aliases, so nothing changes for them, but a new model is a reason to recheck the rules at the next audit. Claude Code 2.1.319 and 2.1.321 fixed several ways a Bash command could slip past permission checks, so the next audit should test the main-branch guard against them and confirm every machine is current. A new setting, `permissions.denyInsteadOfPrompting`, would let unattended runs fail fast instead of waiting on a prompt. The engineering blog has a 2026-11-06 post on agent memory that could not be read this run.

- Added pool tip P151: `permissions.denyInsteadOfPrompting` for unattended runs.
- Flagged for the next audit: the five lean roles against Fable 5.2; `.claude/hooks/guard-main.sh` and the template's deny rules against the Bash bypass fixes; the PostToolUse hook in plugins/sdlc-core after interrupted turns.
- Inbox: `intel/inbox/2026-11-10.md`.

## Week of 2026-11-03

Claude Code moved from 2.1.311 to 2.1.317, and the platform notes brought no new models; the only model news is that fast mode for Opus 4.8 ends on 2026-11-30, which nothing in the factory uses. Two changes touch the guards: hooks that match Bash now also run on Monitor commands, and a new setting blocks writes outside the working directories. Subagents on a different model now take that model's effort level rather than the session's, so the next audit should check that the lean roles' `effort:` lines still apply. The stack-docs source was not read this run.

- Added pool tips P149 (block writes outside the working directories) and P150 (hooks on Monitor commands).
- Flagged for the next audit: the `effort:` frontmatter of the five lean roles (`plugins/sdlc-lean/agents/`).
- Inbox: `intel/inbox/2026-11-03.md`.

## Week of 2026-10-27

Claude Code moved from 2.1.303 to 2.1.311. The change worth the director's attention is that guard hooks failed open on Windows when Git Bash was missing, or when a PowerShell hook exited with code 2; this was fixed in 2.1.309 and 2.1.310, and it adds a second reason to keep every machine current, beside the fail-closed tip (P146). Compaction became safer, and a `SubagentStop` fix means the next audit should check sdlc-core's counters. The platform notes brought API version 2026-10-21 and new SDK majors, which the factory does not use. Last week's digest wrongly said the engineering blog had nothing since May: its 2026-10-13 post on source control was already there, and it has no bearing on the factory.

- Added pool tip P148: keep every machine on a current Claude Code version, because guard hooks failed open on Windows.
- Flagged for the next audit: the `SubagentStop` hook and the handoff check in plugins/sdlc-core, for double counts before 2.1.311.
- Inbox: `intel/inbox/2026-10-27.md`.

## Week of 2026-10-20

Claude Code 2.1.304 is the only release since last week, and nothing in it needs a change. After a compaction Claude is now sent the skill list again, skill hooks are capped at 1,024 per source, and several subagent and hook bugs are fixed, none of which the factory's plugins hit. The platform notes only say inference hooks are out of beta for Enterprise, with no new model or retirement. The engineering blog has a 2026-10-13 post on source control at Anthropic that agrees with the existing guard and review rules. The 2026-10-13 audit triggers stand, and P146 still waits on every machine running 2.1.295 or later.

- No pool tips, rules or plugin changes this week.
- Inbox: `intel/inbox/2026-10-20.md`.

## Week of 2026-10-19

Claude Code moved from 2.1.296 to 2.1.303 and the platform notes added only fast-mode and tracing news, so this was a quiet week. The one change worth the director's attention is idle compaction: a conversation of 200K tokens or more that sits idle is now compacted on its own before the cache expires, and it can be turned off in settings. Hook input is now validated and prompt hooks are capped at 12 at a time, but the factory's hooks are unaffected. The Anthropic engineering blog still has nothing since May. The 2026-10-13 audit triggers stand, and the hook fail-closed tip (P146) still waits on every machine running 2.1.295 or later.

- Added pool tip P147: idle compaction and how to turn it off.
- Inbox: `intel/inbox/2026-10-19.md`.

## Week of 2026-10-13

Three new models arrived: Opus 5.5, Sonnet 5.5 and Haiku 5.5. The lean roles pick them up through
their model aliases with no change, but the charter treats a new model as a reason to recheck the
rules, and no rule has been checked against any model yet. Claude Code 2.1.295 lets a hook fail
closed, so a crashed guard would block instead of letting an action through; the factory should
adopt it once every machine runs 2.1.295 or later. The other changes need nothing from the factory.

- Added pool tip P146: make guard hooks fail closed.
- Flagged for the next audit: R-CTX-008, R-TEAM-003 and the reviewer role, against the new models.
- Inbox: `intel/inbox/2026-10-13.md`.
