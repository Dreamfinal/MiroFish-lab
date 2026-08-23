# ChatGPT Pair-Project Adapter — MiroFish-lab

Provider-specific setup metadata; canonical Project truth remains `AGENTS.md` + `CURRENT_STATE.md`.

Create ChatGPT Projects only for Staff pairs you actually use, for example `MiroFish-lab · Sara` or `MiroFish-lab · Dex`. Prefer **Project-only memory**.

Project instructions template:

```text
BOUND_STAFF: <staff-id>
BOUND_PROJECT: MiroFish-lab
Canonical Agent-Team: C:\Users\Topkisser\Documents\Agent-Team
Canonical Project Repo: C:\Users\Topkisser\Documents\Projects\MiroFish-lab

At each new chat, use RDC/Serena to load only BOUND_STAFF through Agent-Team/skills/staff-load/SKILL.md, then load this Project Repo's AGENTS.md and CURRENT_STATE.md. Do not load another permanent Staff or another code Project in this ChatGPT Project. Direct Agent is default unless the owner explicitly requests Codex Native, Rin, or Hotel. ChatGPT memory is convenience context only; repository state is canonical.
```

Replace `<staff-id>` with one canonical Staff such as `sara`, `dex`, `veda`, or `rex`. To change Staff cleanly, open/create the corresponding other pair Project rather than switching `/a` inside this Project.