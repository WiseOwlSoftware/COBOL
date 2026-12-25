      *>--- conformance-case
      *> id: 2002-SR-14_4-p6-2-control
      *> rules: [2002-SR-14.4-p6, 2014-SR-14.5-p6, SR-14.5.1-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_4-p6-2: a separator period ends the
      *> last statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPERIOC.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A".
           DISPLAY "B"
           STOP RUN.
       END PROGRAM NOPERIOC.
