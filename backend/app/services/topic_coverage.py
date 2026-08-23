"""
topic_coverage.py — topic distribution service (read-only).

Match the entities that already exist in Neo4j against the posts of one
simulation, and report how many posts mention each topic. Shared by both
the probe CLI (scripts/probe_topic_coverage.py) and the GET /topics endpoint,
so the match logic lives in exactly one place (no second copy to drift).

Read-only: reads Neo4j + actions.jsonl. Never writes to either, never touches
the LLM.
"""

import os
import json

MIN_TERM_LEN = 3  # ponytail: substring-match 1-2 char terms ("AI") hit everything → skip them


def fetch_topics():
    """Read all Entity names (+ aliases from attributes_json) from Neo4j. Read-only."""
    from neo4j import GraphDatabase
    from app.config import Config  # lazy: keeps the pure __main__ self-check flask-free

    driver = GraphDatabase.driver(
        Config.NEO4J_URI, auth=(Config.NEO4J_USER, Config.NEO4J_PASSWORD)
    )
    topics = []
    try:
        with driver.session() as session:
            result = session.run(
                "MATCH (e:Entity) RETURN e.name AS name, e.attributes_json AS attrs"
            )
            for rec in result:
                name = rec["name"]
                if not name:
                    continue
                aliases = []
                try:
                    attrs = json.loads(rec["attrs"]) if rec["attrs"] else {}
                    raw = attrs.get("aliases")
                    if isinstance(raw, list):
                        aliases = [str(x) for x in raw if x]
                    elif isinstance(raw, str) and raw:
                        aliases = [raw]
                except (json.JSONDecodeError, TypeError):
                    pass
                topics.append({"name": name, "aliases": aliases})
    finally:
        driver.close()
    return topics


def build_topic_terms(topics):
    """(topic_name, [lowercased match terms]) — drops terms shorter than MIN_TERM_LEN."""
    out = []
    for t in topics:
        terms = [s.lower() for s in [t["name"], *t["aliases"]] if s and len(s) >= MIN_TERM_LEN]
        if terms:
            out.append((t["name"], terms))
    return out


def iter_post_contents(simulation_id):
    """Yield non-empty post content from both platform actions.jsonl (streamed)."""
    from app.config import Config  # lazy: keeps the pure __main__ self-check flask-free
    base = os.path.join(Config.OASIS_SIMULATION_DATA_DIR, simulation_id)
    files = [
        os.path.join(base, "twitter", "actions.jsonl"),
        os.path.join(base, "reddit", "actions.jsonl"),
    ]
    files = [f for f in files if os.path.exists(f)]
    if not files:
        legacy = os.path.join(base, "actions.jsonl")
        if os.path.exists(legacy):
            files = [legacy]

    for path in files:
        with open(path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    data = json.loads(line)
                except json.JSONDecodeError:
                    continue
                args = data.get("action_args") or {}
                content = args.get("content") if isinstance(args, dict) else None
                if content:
                    yield content


def match_content(content, topic_terms):
    """Return the set of topic names whose any term is a substring of content (lowercased)."""
    c = content.lower()
    return {name for name, terms in topic_terms if any(term in c for term in terms)}


def topic_distribution(simulation_id):
    """Per-topic post counts for one simulation, sorted desc with 'Other' last.

    Shape (SPEC feature B):
        {simulation_id, posts_total, posts_matched, posts_other,
         topics: [{topic, count, pct}, ..., {topic: "Other", ...}]}
    pct = round(count / posts_total * 100, 1). posts_total == 0 → topics: [].

    A post can mention several topics, so topic pcts may sum past 100% (each
    counts "posts that mention this topic", not an exclusive share). "Other" =
    posts that matched zero topics, so it never overlaps — always the last bar.
    """
    topic_terms = build_topic_terms(fetch_topics())

    posts_total = 0
    posts_matched = 0
    counts = {}
    for content in iter_post_contents(simulation_id):
        posts_total += 1
        hits = match_content(content, topic_terms)
        if hits:
            posts_matched += 1
            for name in hits:
                counts[name] = counts.get(name, 0) + 1

    if posts_total == 0:
        return {
            "simulation_id": simulation_id,
            "posts_total": 0,
            "posts_matched": 0,
            "posts_other": 0,
            "topics": [],
        }

    posts_other = posts_total - posts_matched

    def pct(n):
        return round(n / posts_total * 100, 1)

    topics = [
        {"topic": name, "count": c, "pct": pct(c)}
        for name, c in sorted(counts.items(), key=lambda kv: kv[1], reverse=True)
    ]
    topics.append({"topic": "Other", "count": posts_other, "pct": pct(posts_other)})

    return {
        "simulation_id": simulation_id,
        "posts_total": posts_total,
        "posts_matched": posts_matched,
        "posts_other": posts_other,
        "topics": topics,
    }


def _selfcheck():
    terms = build_topic_terms([
        {"name": "Bitcoin", "aliases": ["BTC"]},
        {"name": "AI", "aliases": []},  # too short → dropped
    ])
    assert ("AI", ["ai"]) not in terms, "short term should be dropped"
    assert match_content("i bought some btc today", terms) == {"Bitcoin"}
    assert match_content("nothing relevant here", terms) == set()
    # pct math: 1 of 3 posts mention a topic → 33.3%
    assert round(1 / 3 * 100, 1) == 33.3
    print("topic_coverage self-check OK")


if __name__ == "__main__":
    _selfcheck()
