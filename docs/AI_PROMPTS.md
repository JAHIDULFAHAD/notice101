# AI usage log

Tool used: Claude Code (Claude Opus 5.5).

I used Claude Code to write the code. I set the direction, checked each change
against the brief and the wireframe, tested it on the iOS simulator, and asked
for fixes where something didn't match.

Each prompt is copied exactly as I typed it (Banglish). Under it is the same
prompt in plain English, and what came out of it.

---

## 1

> @Assessment Brief.pdf ata flutter diye baniye dow junior labelr and jate ai diye korsy ata boja nah jai oibabe korba and atar sob cuteria full filp up korbe

**In English:** Build this brief in Flutter at a junior level, and meet every
criterion in it.

**Result:** First version of the app: notices list, open a notice in place,
read/unread with rollback, loading / empty / error states, mock API, Bangla
and English, light and dark.

---

## 2

> github ki push diso

**In English:** Has it been pushed to GitHub?

**Result:** Checked the git state and pushed the project.

---

## 3

> Public repo

**In English:** Make it a public repo.

**Result:** Created the public GitHub repo and pushed to it.

---

## 4

> contributes aykahne claude kenw

(with a screenshot of the GitHub contributors list)

**In English:** Why does Claude show up as a contributor?

**Result:** Explained that it came from a `Co-Authored-By` line in the commit
messages.

---

## 5

> Haan, shorao

**In English:** Yes, remove it.

**Result:** Rewrote the commit messages without that line and force-pushed.

---

## 6

> ata jai nah nah new kore arekta repo banabo ata kete

(with a screenshot showing Claude still listed)

**In English:** It's still there. Delete this repo and make a new one.

**Result:** Plan to delete the repo and push again to a new one with the same
name.

---

## 7

> Haan, delete koro

**In English:** Yes, delete it.

**Result:** Deleted the old repo (I gave `gh` the delete permission myself)
and recreated it with clean history.

---

## 8

> @Assessment Brief.pdf ay dockr sob catiriya full fil korso to mane ja korte bolse jebabe bolse ui design jebabe oibabeb

**In English:** Check against the brief: is every criterion met, done the way
it asks, and does the UI match the design?

**Result:** An audit listing what was done and what was missing (Flutter not
on the latest stable, some sizes hard-coded instead of in the theme, a swipe
issue to check).

---

## 9

> Shob thik koro

**In English:** Fix all of it.

**Result:** Upgraded to Flutter 3.50.3 and the packages to match, moved sizes
into the theme (`AppSizes`), checked the swipe on the simulator.

---

## 10

> niser 3 ta agolo ki debug

(with a screenshot of the `⋮` menu)

**In English:** Are the bottom three items debug options? (They looked
indented.)

**Result:** Explained what they are and why they were indented.

---

## 11

> Haan, soja koro

**In English:** Yes, line them up.

**Result:** Changed them to plain menu items so they line up. An active switch
shows "(on)".

---

## 12

> @Assessment Brief.pdf ata te ja bolse ta ase to and atar bahire kiso ase

**In English:** Is everything from the brief there, and is there anything
beyond it?

**Result:** A list of what matches the brief, what was added beyond it, and
what is still left for me to do.

---

## 13

> brief ar bahire extra ja korso ta kete dow only brief ja bola ase ta rakho

**In English:** Remove everything beyond the brief. Keep only what it asks
for.

**Result:** Removed the General chip, the language/theme menu items, the
empty-response switch, Bangla digits, link copying and the unit tests.
Language and light/dark now follow the phone. The `/unread` call stays because
the swipe bonus needs it.

---

## 14

> akhn ki sob thik ase brief r moto

**In English:** Does everything match the brief now?

**Result:** A final check. Left: this log, the screen recording, three old
screenshots, and testing the error state with wifi off.

---

## 15

> Haan, kore dow

**In English:** Yes, do it (retake the old screenshots).

**Result:** Retook the Bangla, dark and empty screenshots.

---

## 16

> ata ki dite bolse

(with a screenshot of this file)

**In English:** What am I supposed to put here?

**Result:** Explained that the brief wants every prompt, exactly as typed, and
what each one was used for.

---

## 17

> prompt golo akto sundor kore dow akto change kore

**In English:** Make the prompts look a bit nicer.

**Result:** This file. The prompts stay exactly as typed, with a clean English
version under each one.
