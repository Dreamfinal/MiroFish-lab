# MiroFish-lab — Project Entry Point

This repository is the canonical project home for the local MiroFish-Offline lab.

## Optional Staff binding

This Project may be worked by the runtime's `BASE_MODEL` without loading any permanent Staff SOUL/MEMORY/SKILLS, as long as the task does not require a named Staff authority under this Project's rules. When Staff context is useful or required, `/a <staff>` overlays that permanent Staff **without changing this Project Repo or working directory**. Resolve the canonical Team Repo from `AGENT_TEAM_HOME` when configured, otherwise from `../../Agent-Team` in the standard `Documents/AI_Workspace/Projects/<project>` layout, then follow `skills/staff-load/SKILL.md` there. `/a` changes Staff only; `/p` changes Project only; both may be given together.

## Load order

1. Read `CURRENT_STATE.md`.
2. Read active decisions in `DECISION_LOG.md`.
3. Read only task-relevant canon such as `README.md`, `SPEC_feature_B_topic_chart.md`, or seed docs.
4. Do not scan the full repository unless the assignment requires it.

## Stable project rules

- MiroFish-Offline is AGPL-3.0; do not copy its code into unrelated projects.
- Agent count is derived from extracted entities; control workload primarily through seed breadth and rounds.
- Simulation prompt and seed should stay English unless the upstream/local implementation changes this constraint.
- Seed entities should be people, groups, or organizations that can plausibly post; avoid floating claims/model names becoming agents.
- The configured PC worker is federated inference capacity, not pooled memory; follow active decisions for worker routing.
- JSON-producing LLM calls that require a schema must use strict structured output per `DECISION_LOG.md`.
- Project truth must remain usable independently from ChatGPT, Codex, Rin, Claude, or the legacy `AI_Project` path.
- Disposable runtime artifacts belong in ignored runtime directories; durable state belongs in `CURRENT_STATE.md` and decisions in `DECISION_LOG.md`.

`CURRENT_STATE.md` is the sole current-state/resume snapshot. Do not create a parallel root `STATUS.md`.