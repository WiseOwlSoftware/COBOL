      *>--- conformance-case
      *> id: pb5122-numeric-signed-group-at-85
      *> rules: [1985-GR-VI.6.3.1.2-p5, SR-8.8.4.4.3-8]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: pb5122-numeric-signed-group-at-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2: "The NUMERIC test cannot be used with an
      *> item whose data description describes the item as alphabetic
      *> or as a group item composed of elementary items whose data
      *> description indicates the presence of operational sign(s)."
      *> The group GS holds a signed item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GS.
           05  S1 PIC S99 VALUE 12.
           05  S2 PIC XX VALUE "12".
       01  GU.
           05  U1 PIC 99 VALUE 12.
           05  U2 PIC XX VALUE "12".
       PROCEDURE DIVISION.
       P1.
<<         IF GS IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
