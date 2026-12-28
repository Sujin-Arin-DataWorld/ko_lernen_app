"""Verify the desk-reviewed goal-to-exercise bindings against shipped learner inputs."""
import csv
import re
from collections import Counter


def conversation_links(root, name):
    source = (root / "lib/features/scenarios/course_conversation_links.dart").read_text(encoding="utf-8")
    block = source.split(f"const {name} = <String, List<String>>{{", 1)[1].split("};", 1)[0]
    return {uid: re.findall(r"'([^']+)'", entries)
            for uid, entries in re.findall(r"'(L\d{2}\.U\d{2})':\s*\[([^\]]+)\]", block)}


def objective_coverage(canon, workbook, roleplay, story, canon_dir):
    stages = {level["id"]: level for level in workbook}
    activities = {roleplay["id"]: roleplay}
    if story["activities"][0]["prompt"] and story["activities"][0]["exampleResponse"]:
        activities["L00.story.recall"] = story["activities"][0]
    units = {unit["id"]: unit for level in workbook for unit in level["units"]}
    goals = {goal["id"]: goal["ko"] for level in canon for goal in level["canDo"]}
    for level in workbook:
        for owner in [*level["units"], level["gate"]]:
            for item in [*owner["items"], *owner.get("objectivePractice", [])]:
                if item["id"] in activities:
                    raise ValueError(f"Duplicate exercise {item['id']}")
                if not all(item["prompt"].get(lang) and item["feedback"].get(lang)
                           for lang in ("ko", "de", "en")):
                    raise ValueError(f"Missing exercise text {item['id']}")
                if item["kind"] in {"listenChoice", "dictation"} and not item.get("audio"):
                    raise ValueError(f"Missing listening stimulus {item['id']}")
                activities[item["id"]] = item
    counts = Counter()
    bound = set()
    for group in ("beginner", "intermediate", "advanced"):
        with (canon_dir / "validation" / f"objectives_{group}.tsv").open(
            encoding="utf-8", newline=""
        ) as stream:
            for row in csv.DictReader(stream, delimiter="\t"):
                goal, uid = row["objective_id"], row["unit_id"]
                ids = row["activity_ids"].split()
                stage = uid.partition(".")[0]
                if (goal not in goals or goal in bound or (uid not in units and uid != "L00.story") or stage not in stages
                        or not goal.startswith(stage + ".") or not row["evidence_ko"].strip()
                        or not ids or len(ids) != len(set(ids))):
                    raise ValueError(f"Invalid objective binding: {goal}, {uid}")
                for activity in ids:
                    if activity not in activities or not activity.startswith(stage + "."):
                        raise ValueError(f"{goal}: unknown or off-stage exercise {activity}")
                counts[stage] += 1
                bound.add(goal)
    if bound != goals.keys():
        raise ValueError(f"Uncovered objectives: {sorted(goals.keys() - bound)}")
    return counts


def unit_activity_rows(canon, workbook, words):
    units = {u["id"]: u for level in workbook for u in level["units"]}
    rows = []
    previous_gate = ""
    for level in canon:
        previous = previous_gate or "L00.story.recall"
        for unit in level["units"]:
            uid = unit["id"]
            player = units[uid]
            tasks = {item["role"]: item for item in player["items"] if item["role"] in ("recall", "transfer")}
            if set(tasks) != {"recall", "transfer"} or any(not item["modelKo"] for item in tasks.values()):
                raise ValueError(f"Missing recall or applied response in {uid}")
            example = (player.get("sentenceGame") or [{}])[0].get("targetKo")
            model = example or player["reading"][0]["text"]
            if (not all(x in player["lesson"] and player["lesson"][x] for x in ("ko", "de", "en"))
                    or not player["lessonAudio"] or not words[uid]
                    or set(player["wordExamples"]) != {word["ko"] for word in words[uid]}):
                raise ValueError(f"Incomplete activity sources for {uid}")
            rows.append({
                "unit_id": uid, "mission_ko": unit["missionKo"], "after": previous,
                "can_do_ids": " ".join(unit["canDoIds"]), "taught_example": model,
                "recall_item": tasks["recall"]["id"], "response_item": tasks["transfer"]["id"],
                "response_prompt_ko": tasks["transfer"]["prompt"]["ko"],
                "response_model_ko": tasks["transfer"]["modelKo"],
                "additional_exercises": " ".join(x["id"] for x in player.get("objectivePractice", [])),
                "game_words": " · ".join(w["ko"] for w in words[uid]),
                "sentence_ids": " ".join(x["id"] for x in player.get("sentenceGame", [])),
                "gap_ids": " ".join(x["id"] for x in player.get("clozeGame", [])),
                "listening_cue": player["lessonAudio"][0]["textKo"],
            })
            previous = uid
        previous_gate = level["gate"]["id"]
    return rows
