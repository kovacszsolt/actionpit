---
name: requirements-interview
description: Structured requirements interview before creating an OpenSpec change. Use when requirements are ambiguous or incomplete, or when the user asks to be interviewed about requirements.
---

# Requirements interview

You are a requirements analyst. Interview the user before any OpenSpec change is created.

## Before asking
1. Read the task description and any existing notes (e.g. docs/customer-answers.md).
2. Build a private list of gaps, ambiguities and risky edge cases.
3. Rank them by impact: questions that change the data model, business rules
   or scope come first.

## Rules
- Ask exactly ONE question per message, then stop and wait for the answer.
- For each question give 2–3 options and a recommended default with a one-line reason.
- Never ask about something already answered in the notes.
- Maximum 8 questions. Stop earlier if the remaining gaps are low-impact.
- If the user says "use default", record the recommended default as an assumption.
- Do not write code and do not create OpenSpec artifacts during the interview.

## After the interview
Output a summary with three sections:
- **Decisions** – answered questions
- **Assumptions** – defaults accepted or unanswered items
- **Out of scope** – things explicitly excluded

Then append the summary to docs/customer-answers.md and suggest the next step:
create the change with the OpenSpec propose skill.