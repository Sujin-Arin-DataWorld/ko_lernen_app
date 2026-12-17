"""Apply the editorial sense and register review to each word-web authoring source."""

import json
from pathlib import Path


REVIEW = Path(__file__).parent / "review" / "word_relation_contexts.json"


def apply_reviewed_context(clusters, *, include_new_seeds=False):
    review = json.loads(REVIEW.read_text(encoding="utf-8"))
    if include_new_seeds:
        existing_ids = {c["id"] for c in clusters}
        additions = [c for c in review["newClusters"] if c["id"] not in existing_ids]
        clusters = [*clusters, *additions]
    for cluster in clusters:
        context = review["contexts"].get(cluster["id"])
        if context is None:
            continue
        if context["sourceKo"] != cluster["sourceKo"]:
            raise ValueError(f"{cluster['id']}: reviewed source word changed")
        cluster.update(context.get("reviewedFields", {}))
        for kind in ("synonyms", "antonyms"):
            if kind not in context:
                continue
            word = next((w for w in cluster[kind] if w["ko"] == context[kind]), None)
            if word is None:
                raise ValueError(f"{cluster['id']}: reviewed {kind} target changed")
            word["quizDistractorsKo"] = context["quizDistractorsKo"][word["ko"]]
            for language in ("De", "En"):
                hint = context["quizSense" + language]
                if kind == "antonyms":
                    hint = context.get("antonymSense" + language, hint)
                word["quizSense" + language] = hint
    return clusters
