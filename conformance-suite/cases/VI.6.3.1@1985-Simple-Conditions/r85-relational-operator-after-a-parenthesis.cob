      *>--- conformance-case
      *> id: r85-relational-operator-after-a-parenthesis
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-relational-operator-after-a-parenthesis-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "A space must precede and follow each
      *> reserved word comprising the relational operator."
      *> GREATER follows the right parenthesis at once; a space follows
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ROAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF (N)GREATER M DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
