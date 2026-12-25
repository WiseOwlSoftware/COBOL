      *>--- conformance-case
      *> id: sign-condition-of-literals-only-85-control
      *> rules: [1985-GR-VI.6.3.1.5-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sign-condition-of-literals-only-85: the
      *> expression refers to the variable N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNLITSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
           IF N - 7 IS NEGATIVE DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
