# ChatGPT Project Adapter — MiroFish-lab

Provider-specific setup metadata; canonical Project truth remains `AGENTS.md` + `CURRENT_STATE.md`.

Create one ChatGPT Project named `MiroFish-lab` (or another clearly project-scoped name). Prefer **Project-only memory** when available.

Project instructions template:

```text
BOUND_PROJECT: MiroFish-lab
DEFAULT_ACTOR: BASE_MODEL
Canonical Agent-Team: C:\Users\Topkisser\Documents\AI_Workspace\Agent-Team
Canonical Project Repo: C:\Users\Topkisser\Documents\AI_Workspace\Projects\MiroFish-lab

At each new chat, load this Project Repo's AGENTS.md and CURRENT_STATE.md. Do not preload any permanent Staff SOUL, MEMORY, or SKILLS. Work as the base model unless the current chat explicitly requests /a <staff>; only then load that Staff through Agent-Team/skills/staff-load/SKILL.md while keeping MiroFish-lab bound. Obey this Project's role/authority rules: if the requested task requires a named Staff authority, do not bypass that gate with the base model; load the required Staff before gated work.

Never infer an active Staff actor from ChatGPT Project memory or another chat. A Staff overlay is chat-local. To return from a Staff-loaded chat to a clean base model, start a New chat. Do not bind another code Project inside this ChatGPT Project. Direct execution is default unless the owner explicitly requests Codex Native, Rin, or Hotel. ChatGPT memory is convenience context only; repository state is canonical.
```

Typical use:

- New chat + normal request -> pure/base model + MiroFish-lab context.
- New chat + `/a sara` -> Sara overlay + MiroFish-lab context.
- New chat + `/a dex` -> Dex overlay + MiroFish-lab context.
