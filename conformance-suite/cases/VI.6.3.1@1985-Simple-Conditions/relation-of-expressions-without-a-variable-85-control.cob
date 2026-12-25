      *>--- conformance-case
      *> id: relation-of-expressions-without-a-variable-85-control
      *> rules: [1985-SR-VI.6.3.1.1-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of relation-of-expressions-without-a-variable-85:
      *> the expression refers to the variable N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELEXPLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF N + 1 = 2 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
