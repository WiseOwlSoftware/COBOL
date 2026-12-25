      *>--- conformance-case
      *> id: r85-value-list-at-a-data-item
      *> rules: [1985-GR-VI.5.15.5-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the literals are in the entry"}
      *> control: r85-value-list-at-a-data-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.5 GR2: "Format 2 can be used only in connection
      *> with condition-names". Format 2 is the one that allows more
      *> than one literal. The marked entry of level 01 has two
      *> literals and no THRU phrase.
      *> Fails if the list is accepted and its first literal taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5VLI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N PIC 9 VALUE 1 2.
           88  C VALUE 1 2.
       PROCEDURE DIVISION.
       P1.
           IF C DISPLAY "C" ELSE DISPLAY "NOT C".
           STOP RUN.
