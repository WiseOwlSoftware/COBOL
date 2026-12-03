## A switch mnemonic-name and a computer-name draw the message that names what they are (PB6711, PB6714)

Wave 20262301, group A. The branch carried the three commits of `notes-1985-diag-defects-20261202` (the notes PB6711 to PB6714 and
their entry, DEVLOG 4321) and finished PB6711 and PB6714 at their roots.

**PB6711.** `MOVE SW1 TO V`, SW1 a switch mnemonic-name SPECIAL-NAMES declares, drew COBOL1639 "'SW1' is not defined". Re-probe on
this build reproduced it. `NameResolution.ReportUnidentified` now asks the mnemonic table, the one `MnemonicRegistry` reads, before it
says "not defined", and names the word as the mnemonic-name of a switch-name, device-name or feature-name that SPECIAL-NAMES declares.
That report is the one every data-name reference reaches, so `DISPLAY SW1`, `MOVE V TO SW1` and a device mnemonic draw it too, while
an undeclared name keeps "not defined". Golden `pb6711-move-of-a-switch-mnemonic-name-85`.

**PB6714.** Three faults at the computer-name slot, all reproduced:
- LENGTH, RANDOM and SUM cited the general reserved-word rule; `ClosedFormats.ComputerNameRefusal` now cites §1985:IV.4.2.2.1 SR2b.
- A reserved verb (ENTER, RECEIVE) there began a bare-verb sentence, so the report stood at the period after it as COBOL0001.
  `PeriodOfAnIncompleteVerbSentence` now yields to `ClosedFormats.ComputerNameSlotAt`, and the word's COBOL7654 stands.
- `A-` is cut by the lexer into `A` and a hyphen; the word screen joins and refuses it once (COBOL2773), and the parse then died at
  the next token and reported that too. `OffendingPosition.FollowsAHyphenEdgeWord` marks that error and the strategy counts it
  without reporting it (a first attempt that skipped the count made the parse look clean and crashed the binder on `01 A- PIC X.`).
  The same change removes the COBOL1941 after `01 A- PIC X.`, which `WordCharacterScreenTests` had pinned since PB4278; the test now
  pins its absence and a computer-name twin.
Goldens `pb6714-length-as-computer-name-85`, `pb6714-enter-as-computer-name-85`, `pb6714-hyphen-ended-computer-name-85`.

Self-review. A helper in `WordCharacterScreen` became internal so the position reads one definition of a word-character token; the
host's ToUpperInvariant was caught by `CobolNameFoldDriftTests` and replaced by `CobolKeywords.Same`. The python edits had written CRLF
over three LF files; restored to LF before the commit.
