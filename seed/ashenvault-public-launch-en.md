# Ashenvault — Public Launch Devlog (Show-HN)

A Thai indie studio has released a launch devlog for its game **Ashenvault** — a
steampunk-survival sandbox TTRPG that uses **AI as a Thai-language Dungeon Master**,
running entirely on a local LLM on an 8GB RTX 5060 laptop GPU, with no cloud.

The launch post makes three core claims:

1. **"A 4B model (gemma3:4b) works as a real, playable AI Dungeon Master that runs
   coherently for many hours without losing the plot"** — on an 8GB laptop GPU,
   narrating at about 4 seconds per turn.

2. **"A human-like 7-layer memory architecture (a context allocator + a decay engine
   that fades memories vivid→gist→vague, plus fog-of-war: the real world lives in
   game state and the player only knows what reaches them via carrier pigeons and
   tavern rumors) is what makes a small AI-DM actually work."**

3. **"100% fully offline, fully Thai-language, with zero data sent to the cloud. All
   mechanics (dice, damage, time, economy, war) are deterministic code; the LLM only
   does the language work."**

## Factions speaking on social media (each with a different stance)

- **The local-LLM community (r/LocalLLaMA)** — the real skeptics about the quality
  ceiling of a 4B model. They have seen 4B models lose the thread and produce
  word-salad many times, and will push hardest on Claim #1.
- **TTRPG / D&D purists** — believe "AI cannot be a DM; it lacks the human touch and
  improvisation." They worry about immersion and the meaning of playing with friends.
- **AI researchers and engineers** — interested technically, questioning whether the
  context architecture scales to 1000+ turns and whether decay will forget important
  things.
- **Gaming media and content creators** — frame it as hype vs reality; they want to
  see real gameplay footage, not just a demo.
- **Cynics** — "another AI slop," "pretty demo, breaks in real play."
- **Thai gamers** — happy that it is in their native language, but worried the niche
  is too small to survive commercially.

## The central tension to debate

Claim #1 (a 4B model that genuinely plays for hours) is the heart that every faction
will scrutinize — who believes it, who tears it down, and once the live demo meets
reality (if the narration breaks or gets boring), how does sentiment flip, and which
claim collapses first?
