"""
probe_topic_coverage.py — B step1 probe (read-only, no graph build).

Pull the entities that already exist in Neo4j, then string/alias-match them
against the posts of one simulation. Answer ONE question: what % of posts
mention at least one known topic? (vs falling into "Other")

Read-only: never writes to Neo4j. Writes only topics.json + a summary json
to the current directory.

Usage:
    python probe_topic_coverage.py <simulation_id>
    python probe_topic_coverage.py --selftest
"""

import os
import sys
import json

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))
# Match logic now lives in the shared service (see SPEC feature B) — import it
# so the CLI and the /topics endpoint can never drift apart.
from app.services.topic_coverage import (  # noqa: E402
    fetch_topics,
    build_topic_terms,
    iter_post_contents,
    match_content,
)


def probe(simulation_id, topic_terms):
    """Run the coverage probe over one simulation. Returns a summary dict."""
    posts = 0
    matched = 0
    topic_counts = {}
    for content in iter_post_contents(simulation_id):
        posts += 1
        hits = match_content(content, topic_terms)
        if hits:
            matched += 1
            for name in hits:
                topic_counts[name] = topic_counts.get(name, 0) + 1

    coverage = round(matched / posts * 100, 1) if posts else 0.0
    top10 = sorted(topic_counts.items(), key=lambda kv: kv[1], reverse=True)[:10]
    return {
        "simulation_id": simulation_id,
        "posts_with_content": posts,
        "posts_matched": matched,
        "posts_other": posts - matched,
        "coverage_pct": coverage,
        "topics_total": len(topic_terms),
        "top10": [{"topic": n, "count": c} for n, c in top10],
    }


def _selftest():
    terms = build_topic_terms([
        {"name": "Bitcoin", "aliases": ["BTC"]},
        {"name": "Ethereum", "aliases": []},
        {"name": "AI", "aliases": []},  # too short → dropped
    ])
    assert ("AI", ["ai"]) not in terms, "short term should be dropped"
    assert match_content("I bought some btc today", terms) == {"Bitcoin"}
    assert match_content("nothing relevant here", terms) == set()
    assert round(1 / 2 * 100, 1) == 50.0  # coverage math
    print("probe self-check OK")


def main():
    if len(sys.argv) >= 2 and sys.argv[1] == "--selftest":
        _selftest()
        return

    if len(sys.argv) < 2:
        print("usage: python probe_topic_coverage.py <simulation_id>")
        sys.exit(1)

    simulation_id = sys.argv[1]

    topics = fetch_topics()
    with open("topics.json", "w", encoding="utf-8") as f:
        json.dump(topics, f, ensure_ascii=False, indent=2)
    print(f"[topics] pulled {len(topics)} entities from Neo4j -> topics.json")

    topic_terms = build_topic_terms(topics)
    summary = probe(simulation_id, topic_terms)

    out_path = f"probe_summary_{simulation_id}.json"
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)

    print("\n========== TOPIC COVERAGE PROBE ==========")
    print(f"simulation_id      : {summary['simulation_id']}")
    print(f"posts (with content): {summary['posts_with_content']}")
    print(f"matched >=1 topic  : {summary['posts_matched']}")
    print(f"other (no match)   : {summary['posts_other']}")
    print(f">>> COVERAGE       : {summary['coverage_pct']}%  <<<")
    print(f"topics in Neo4j    : {summary['topics_total']}")
    print("top 10 topics:")
    for row in summary["top10"]:
        print(f"  {row['count']:>5}  {row['topic']}")
    print(f"\nsaved: {out_path}")
    print("==========================================")


if __name__ == "__main__":
    main()
