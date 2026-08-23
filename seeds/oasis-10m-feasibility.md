# BACKWARD-REASONING FEASIBILITY BRIEF — "Oasis Trade" News Engine

<!--
วิธีใช้ (Rex): อัปโหลดไฟล์นี้ทั้งไฟล์เข้า MiroFish (Step 1).
ถ้ามีช่อง scenario/topic แยก ให้ก๊อปส่วน "## COUNCIL SIMULATION PROMPT" ไปวางในช่องนั้น;
ถ้าไม่มีช่องแยก อัปโหลดทั้งไฟล์ได้เลย — prompt อยู่ท้ายเอกสารแล้ว engine จะอ่านต่อเนื่อง.
เนื้อหาเขียน eng ให้ qwen2.5:7b ทำงานแม่นสุด แล้วค่อยกดปุ่ม "ไทย" แปล report.
-->

## SUCCESS STATE (assumed already true — do NOT assume it is easy)

Our news content has gone viral and reaches **10,000,000 reads per day**,
worldwide, sustained (not a one-day spike). Readers stay because of adjacent
features tied to the news. Daily reads break down by acquisition channel:

| Channel                            | Claimed daily reads |
|------------------------------------|---------------------|
| Social (shares / feeds)            | 4,000,000           |
| Search engines (organic / Discover)| 3,000,000           |
| Habitual / returning feature use   | 2,000,000           |
| Direct (typed / app / loyal)       | 1,000,000           |
| **TOTAL**                          | **10,000,000 / day**|

## WHAT THE PRODUCT IS

Oasis Trade = a global marketplace for AI trading bots (copy-trade). Users
discover, verify, test and run vetted "AI Traders" under controlled risk.
The NEWS vertical is the top-of-funnel: economic / market news that pulls a mass
audience in, who then convert into the trading marketplace. Revenue = copy-trade
fees, subscription, API, partners. Creators of AI bots earn a bonus share.

## REALITY ANCHORS (judge against reality, not vibes)

- Thailand's #1 news portal (Sanook) ~= 61M visits/MONTH ~= ~2M visits/day.
- Thairath ~= 18.6M visits/month recently.
- Therefore 10M READS/DAY on ONE platform ~= several times the #1 site in
  Thailand — i.e. top-tier regional / global scale, not a new site.
- Viral traffic is normally spiky (peaks then decays), not flat every day.
- Organic search at scale needs thousands of ranking pages + months / years.
- 2M habitual DAU implies multi-million MAU with strong retention.

## THE QUESTION FOR THE COUNCIL

Backward-reason from the success state. For 10M/day to be TRUE:
(1) Is each channel number realistic? (2) What MUST have been true to reach it?
(3) What concrete actions had to be executed? (4) Where does it break first?

---

## COUNCIL SIMULATION PROMPT

SIMULATION ROLE: You are a CRITICAL STRATEGY COUNCIL using BACKWARD REASONING.
The success state (10M reads/day) is GIVEN. Your job is NOT to cheer — it is to
falsify it. Assume it happened, then prove what had to be true, and find where
the chain snaps. Default to skeptical. Cite the reality anchors above.

GENERATE THESE COUNCIL PERSONAS (each owns one number / one risk):

1. Skeptical VC — "10M/day is fantasy until proven; what's the binding constraint?"
2. Growth / Performance Marketer — OWNS the Social 4M/day. Backward-reason the
   share-cascade: how many posts/day, what viral coefficient, how it stays daily.
3. SEO / Content Strategist — OWNS Search 3M/day. How many ranking pages, which
   queries, Google Discover dependency, time to build.
4. Product / Retention Lead — OWNS Habitual 2M DAU. Required MAU, retention curve,
   what feature makes people return EVERY day.
5. Brand / Community Lead — OWNS Direct 1M/day. App installs, loyalty, word-of-mouth.
6. Infra / Data Engineer — can the stack SERVE 10M reads/day? cost, CDN, DB at
   scale, failure during market volatility.
7. Compliance / Risk Officer — does forex / copy-trade regulation (e.g. SEC, Thai
   SEC "กลต", country bans) choke the funnel or the conversion?
8. Hostile Competitor — actively tries to make this fail (buy ads in front, smear
   "scam platform", poach creators, clone the model).
9. Target user A — retail trader, curious, FOMO-driven. Would I come back daily?
10. Target user B — non-trader news reader. Would I read AND convert, or just bounce?

EACH PERSONA OUTPUTS (backward reasoning):

- "For my number / domain to be true, the following MUST already be true: ..."
- Realistic? give a probability (0-100%) and WHY, judged vs the reality anchors.
- Required ACTIONS (concrete, what the team must execute to make it real).
- Breaking point / kill criteria: the first thing that makes my number collapse.

REQUIRED REPORT:

1. PER-CHANNEL VERDICT — is each of 4M / 3M / 2M / 1M realistic? prob + reason.
2. OVERALL VERDICT — feasible / only-if / fantasy, and name the SINGLE binding
   constraint that decides it.
3. PRECONDITION TREE — backward from 10M/day: the must-be-true conditions,
   ranked, with dependencies (X requires Y requires Z).
4. ACTION LIST — concrete moves to turn each precondition real (owner-style tasks).
5. KILL CRITERIA — where the plan snaps first; the earliest warning signal.
6. REALISTIC INTERIM TARGET — if 10M/day isn't reachable soon, what IS the honest
   12-month target and the cheapest credible path toward it.
