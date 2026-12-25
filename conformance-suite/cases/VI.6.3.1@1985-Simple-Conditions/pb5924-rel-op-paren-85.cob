      *>--- conformance-case
      *> id: pb5924-rel-op-paren-85
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-rel-op-paren-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "A space must precede and follow each
      *> reserved word comprising the relational operator."
      *> A left parenthesis follows GREATER at once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF N GREATER(M) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
