      *>--- conformance-case
      *> id: cond-name-without-value-in-cd-85
      *> rules: [1985-GR-VI.5.15.6-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: value-clauses-of-the-communication-section-85
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR1c: "In the Working-Storage Section and
      *> Communication Section, the VALUE clause must be used in
      *> condition-name entries." The entry of M-Z has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V88CD.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CDREC.
           05  FILLER PIC X(10).
           05  MARK PIC X VALUE "Z".
<<             88  M-Z.
           05  DEST PIC X(12) VALUE "QUEUE-ONE".
       PROCEDURE DIVISION.
       P1.
           DISPLAY MARK.
           STOP RUN.
