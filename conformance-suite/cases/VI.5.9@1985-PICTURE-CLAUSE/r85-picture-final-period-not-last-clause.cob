      *>--- conformance-case
      *> id: r85-picture-final-period-not-last-clause
      *> rules: [1985-GR-VI.5.9.5-5]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-final-period-not-last-clause-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR5: "If the insertion character is the last
      *> symbol in the PICTURE character-string, the PICTURE clause
      *> must be the last clause of that data description entry and
      *> must be immediately followed by the separator period."
      *> In the marked line a comma and not a space follows the period,
      *> so the period is the last symbol of the character-string; the
      *> comma and its space are a separator, and a USAGE clause
      *> follows. (A period and a space would end the entry, and any
      *> compiler refuses what follows it.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85FPER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC 99., USAGE DISPLAY.
       PROCEDURE DIVISION.
       P1.
           MOVE 12 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
