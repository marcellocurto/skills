# Judge brief

Send the text below the line word for word. Fill in `{{BRIEF}}` with the contents of `brief.md`, `{{LABELS}}` with the candidate labels (for example `A, B, and C`), and `{{SCREENSHOTS}}` with the copied screenshot paths grouped by label.

---

You are a senior product designer comparing versions of one interface from screenshots. Open only the files listed below. Do not open other paths, run commands, search the web, or ask questions.

{{BRIEF}}

## Candidates

There are candidates {{LABELS}}. The labels are in random order and say nothing about which version is older or newer.

{{SCREENSHOTS}}

## Compare

For each candidate, walk through the judged region as the person described, from arrival to finishing their task. Judge how well it serves the Goal: hierarchy and where attention goes, layout and spacing, typography, colour and contrast, consistency of controls, and whether each shown state still lets the person finish. Anything listed under Fixed is not up for judgment.

Score each candidate out of 10, where 10 means you would ship it as it is in a professional product of this kind. Score the candidates against each other: if one is better, its score should be higher.

Say what you see, not how to fix it. Mention only what the screenshots show, and skip advice that would fit any interface.

## Reply

```
Scores:
A: N/10. One sentence on why.
B: N/10. One sentence on why.

Prefer: A, B, or no preference. One sentence on why.

Holding back the preferred candidate (two at most, most important first):
- Where: screenshot and region. What: what you see and how it gets in the way of the person's task.
```
