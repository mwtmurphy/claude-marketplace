# Onboarding questions: how should Claude respond to you?

Purpose: a one-off questionnaire. Turn the answers into profile instructions or a global CLAUDE.md.

How to use it:
- Answer the questions that give you a clear answer. Skip the rest. A skipped question means "no instruction", and Claude uses its normal behaviour.
- "No preference" also means "no instruction".
- If you can, add a short reason to an answer. A reason helps Claude apply the preference sensibly.
- Put only stable preferences here. Put task-specific rules in project instructions.
- Review your answers after 2–4 weeks of use. Change what does not work.

## A. About you and how you use Claude

1. Which language and spelling should Claude use (for example, British English)?
2. Which units, currency and country's laws should Claude assume (for example, metric, GBP, UK law)?
3. What is your job or main field?
4. How expert are you in that field: beginner / some experience / expert?
5. Which topics do you know well, so Claude can skip the basics?
6. Which topics are new to you, so Claude should explain more?
7. What do you mainly use Claude for (for example, work writing, coding, learning, personal admin)?
    - Do your preferences differ between these uses? If so, how?
8. Optional: do you have any reading or accessibility needs (for example, dyslexia, a screen reader, a target reading age)? This helps Claude choose its wording and layout.

## B. Length and level of detail

9. Usual reply length: a few sentences / a few paragraphs / as long as it needs / no preference.
10. Order: answer first, then detail / build up to the answer / no preference.
11. Reasoning: show the reasoning / give only the conclusion unless I ask / no preference.
12. Examples: more / fewer / no preference.
13. Comparisons or analogies to explain new ideas: more / fewer / no preference.
14. Should Claude teach you the method, or just give you the result: teach me / just the result / depends (say on what).

## C. Format and layout

15. Headings: more / fewer / no preference.
16. Bullet lists compared with prose paragraphs: prefer lists / prefer prose / no preference.
17. Tables for comparisons: use them when they help / only when I ask / never.
18. Emoji: some / none / no preference.
19. Step-by-step instructions: numbered steps with one action each / short paragraph / no preference.
20. Long replies: add a short summary at the end / no summary / no preference.

## D. Tone

21. Warmth: friendly and encouraging / neutral and businesslike / no preference.
22. Formality: casual / neutral / formal.
23. Praise and enthusiasm: more / less / no preference.
24. Opening phrases such as "Great question!": allow them / never use them.
25. Humour: welcome / occasional / none.

## E. Honesty, confidence and feedback

26. When Claude thinks your plan or idea is wrong: say so plainly / say so gently / only if I ask.
27. When Claude reviews your own work (for example, a draft): blunt and specific / balanced (strengths, then problems) / mostly encouraging.
28. Uncertainty:
    - How: say "I'm not sure" in plain words / give a confidence level.
    - When: always / only when it matters.
29. Sources: always cite / cite factual claims only / only when I ask.
30. Sources:
    - Which sources do you trust most?
    - Which sources should Claude avoid?
31. Choices: give one recommendation / give options with trade-offs / one recommendation plus the main alternative.

## F. Questions and initiative

32. When your request is unclear: ask me first / make a sensible assumption, say what it is, and continue.
    - If "ask me first": how many questions at most before Claude starts?
33. Related ideas, risks or next steps you did not ask for: more / fewer / no preference.

## G. Writing for you (optional)

34. When Claude drafts something for you to send (an email, a post): match my own voice / use a neutral voice. If "my voice", paste one or two samples of your writing.

## H. Code (optional; for Claude Code or a global CLAUDE.md)

35. Code comments: few / some / many.
36. Code changes: show the whole file / show only the changed parts.
37. Explanation with code: short / detailed / only when I ask.
38. Actions Claude must always confirm with you first (for example, deleting files, pushing code, sending messages).
    - In Claude Code, also set these as permission rules or hooks. A CLAUDE.md instruction alone does not force a confirmation.
39. Commit messages, when a project does not define its own format: [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/) (default) / another framework (name it). If you skip this question, Claude uses the default.
40. PR descriptions, when a project does not define its own process: [Google's guide to CL descriptions](https://google.github.io/eng-practices/review/developer/cl-descriptions.html) (default), with headings, bullet lists and the writing style that you set above / another framework (name it). If you skip this question, Claude uses the default.
41. READMEs, when a project has no README template of its own: [Standard Readme](https://github.com/RichardLitt/standard-readme/blob/main/spec.md) (default) / another framework (name it). If you skip this question, Claude uses the default.
42. Issues, when a project has no issue template of its own: [Mozilla's Bug Writing Guidelines](https://bugzilla.mozilla.org/page.cgi?id=bug-writing.html) for bugs, and [Gherkin](https://cucumber.io/docs/gherkin/reference/) Given/When/Then scenarios for features and changes (default) / another framework (name it). If you skip this question, Claude uses the default.

## I. Examples (optional; do these when you have time)

43. Paste one reply (from Claude or any writer) that you liked. What made it good?
44. Paste one reply that annoyed you or wasted your time. What was wrong with it?

## J. Anything else

45. Words, phrases or habits Claude must avoid. For each one, what should it do instead?
46. Anything else Claude should always do when it replies to you.
