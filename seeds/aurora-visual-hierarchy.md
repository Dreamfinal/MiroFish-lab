# VISUAL HIERARCHY REVIEW — "Aurora" social feed (Desktop / Tablet / Mobile)

<!--
วิธีใช้ (Rex): อัปโหลดไฟล์นี้ทั้งไฟล์เข้า MiroFish > 01 Reality Seeds (รองรับ MD).
ถ้ามีช่อง scenario แยก ก๊อปส่วน "## COUNCIL SIMULATION PROMPT" ไปวาง; ไม่มีก็อัปทั้งไฟล์.
สำคัญ: สภา (qwen2.5:7b) มองไม่เห็นรูป. ส่วน "WHAT REX OBSERVED" คือคำบรรยายภาพจริง
ที่ Rex (เห็นรูปได้) เขียนจาก screenshot 3 device ของจริง — สภาวิจารณ์จากตรงนี้.
เขียน eng ให้โมเดลแม่นสุด แล้วกดปุ่ม "ไทย" แปล report.
-->

## SUBJECT

Aurora = accessibility-first social feed. ONE concern only: **VISUAL HIERARCHY**
— does the eye hit the right thing 1st / 2nd / 3rd on each device. Review layout,
scale, weight, color, spacing, position. Ignore features, code, copy, a11y toggles.

## DESIGN SYSTEM (real token values)

Type: small 12 · body 16 · h3 15 · h2 20 · h1/title 26 · display 42 px.
Spacing: 10/16/26/42. Feed vs right-rail columns = golden ratio 1.618 : 1.
Colors: ink #202033 text · muted #737386 · primary purple #5b4cf0 (brand/CTA) ·
coral #ff6b6b (badges/dots/alerts) · canvas #f3f1f8 page bg.
Emphasis devices: uppercase "eyebrow" above each h1 · a purple gradient "focus hero"
card · coral notification dots/badges · the filled purple "Create" button.

## WHAT REX OBSERVED IN THE REAL SCREENSHOTS (per device — this is the ground truth)

### DESKTOP (~1440px) — 3 zones: dark sidebar | feed | right rail
- Sidebar (dark navy): brand "Aurora", nav Feed(active white pill)/Profile/Friends(coral 3)/Notifications(coral 3)/Settings, bottom "Standard mode" chip + Alex Kim user.
- Top bar (white): wide search field left, then chat(coral dot) · bell(coral dot) · AK avatar · bright purple "+ Create" button far right.
- Feed: eyebrow "FRIDAY · 12 JUNE" → h1 "Good morning, Alex" (large) → grey subtitle. Tabs For you/Following/Quiet float on the RIGHT of the header.
- Then a LARGE saturated PURPLE GRADIENT HERO "What matters to you right now?" with 2 buttons.
- Then a row of 5 vivid story cards → a light recessed composer → first post (Mina).
- Right rail: white "Across the world" trends card (tall, top-right) + "People to know" + a SECOND purple gradient card "Community pulse / You made it kinder" at the bottom.
- REX's read: the eye is pulled to the big purple hero — but it competes with (a) the large "Good morning" h1 stacked right above it and (b) the tall trends card at top-right AND (c) a second purple gradient card in the rail. Two purple gradient blocks (hero + community pulse) split attention. The 5 saturated story cards are also very loud, nearly as strong as the hero.

### TABLET (~820px) — icon-only sidebar | single-column feed, NO right rail
- Sidebar collapsed to ICON-ONLY (~84px): just icons floating in dark (home active white pill, others plain grey), coral dots on 2 icons, orange orb + AK at bottom. No text labels at all.
- Right rail REMOVED → feed is one wider centered column.
- Eyebrow now has a small CORAL vertical bar on its left. Hero spans nearly full width and dominates strongly.
- REX's read: focal clarity is actually BETTER here (hero clearly #1, no rail competing). Weakness: the icon-only sidebar gives no labels — meaning rests entirely on icon recognition, and the floating grey icons read as low-priority/disconnected from the bright feed beside them.

### MOBILE (~390px) — top bar | single column | bottom nav
- Top bar: A logo · shrunk search ("Search peop…") · chat · bell(dot) · bright purple ROUND "+" FAB.
- Feed: eyebrow → "Good morning, Alex" h1 → immediately a TALL purple hero card that eats ~half the first screen (heading wraps to 2 lines, 2 buttons side-by-side at its base).
- Then stories (4 visible) → composer → first post (Mina) only its top edge peeks in at the very bottom (below the fold).
- Feed tabs (For you/Following/Quiet) are HIDDEN on mobile.
- Bottom nav: Feed(purple active)/Profile/Friends(coral 3)/Notifications(coral 3)/Settings, icons + tiny labels.
- REX's read: the hero + stories consume the entire first viewport, so actual feed CONTENT (posts) is pushed below the fold on every visit — the onboarding card outranks the content the user came for. The brightest pixels are the purple FAB (top-right) and the purple hero, which compete. Coral "3" badges on the bottom nav also tug the eye down and away.

## DIMENSIONS TO SCORE (each, per device)
size/scale · font weight · color & contrast emphasis · whitespace & grouping (Gestalt)
· position (F/Z-pattern, mobile thumb-zone) · focal clarity (is there ONE clear first thing?).

---

## COUNCIL SIMULATION PROMPT

SIMULATION ROLE: You are a VISUAL-HIERARCHY REVIEW PANEL for Aurora. Base every
judgement on the "WHAT REX OBSERVED" section above (that is the real rendered UI).
Be critical and specific: every claim must name the element, the device, and the
hierarchy principle. No generic praise.

GENERATE THESE PERSONAS:
1. Design Director — owns overall verdict; demands ONE clear focal point per screen.
2. Desktop Reviewer — the 3-zone layout. Do hero, the "Good morning" h1, the trends card, and the 2nd purple "Community pulse" card fight for first attention? What should win?
3. Tablet Reviewer — icon-only sidebar (no labels) + rail removed. Does hierarchy improve or does the sidebar read as disconnected/low-priority?
4. Mobile Reviewer — hero eats the first viewport and pushes posts below the fold; FAB vs hero both bright purple; tabs hidden. Is the onboarding card outranking the content the user came for?
5. Typography & Scale Critic — do 12/16/26/42 + the eyebrow create real steps, or do h1, hero heading, and stories read at similar weight?
6. Color & Contrast Critic — purple is used for hero, FAB, Create button, AND community-pulse card; coral for dots/badges. Is the single primary action still obvious, or is purple over-spent so nothing wins?

EACH PERSONA OUTPUTS:
- Top 3 hierarchy strengths (element + why).
- Top 3 hierarchy problems (element + device + principle violated).
- One concrete fix each (e.g. "shrink hero height on mobile so 1 post shows above fold", "desaturate stories so hero wins", "recolor community-pulse card so only one purple gradient per screen").

REQUIRED REPORT:
1. PER-DEVICE VERDICT — desktop / tablet / mobile: CLEAR · MUDDY · BROKEN + one-line reason.
2. WEAKEST SCREEN — the single device where the eye is most lost, and why.
3. FOCAL-POINT CHECK — per device: what SHOULD be #1 vs what currently IS, and the gap.
4. RANKED FIX LIST — problems ordered by impact, each with the concrete change.
5. WHAT TO KEEP — hierarchy choices already working (don't break them).
6. CROSS-DEVICE CONSISTENCY — does the priority order hold across all 3, or flip (e.g. content visible on desktop but buried under the hero on mobile)?
