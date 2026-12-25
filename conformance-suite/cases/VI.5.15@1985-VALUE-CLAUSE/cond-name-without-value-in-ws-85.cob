      *>--- conformance-case
      *> id: cond-name-without-value-in-ws-85
      *> rules: [1985-GR-VI.5.15.6-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: cond-name-without-value-in-ws-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR1c: "In the Working-Storage Section and
      *> Communication Section, the VALUE clause must be used in
      *> condition-name entries." The entry of W-A has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V88WS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "A".
<<         88  W-A.
       PROCEDURE DIVISION.
       P1.
           DISPLAY W.
           STOP RUN.
