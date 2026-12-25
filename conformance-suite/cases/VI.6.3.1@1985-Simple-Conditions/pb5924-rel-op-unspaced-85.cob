      *>--- conformance-case
      *> id: pb5924-rel-op-unspaced-85
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-rel-op-unspaced-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "A space must precede and follow each
      *> reserved word comprising the relational operator." The
      *> relation character = is a reserved word (§1985:IV.4.2.2.1.3).
      *> No space precedes or follows the operator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF N=M DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
