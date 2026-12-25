      *>--- conformance-case
      *> id: stop-non-integer-literal-85
      *> rules: [1985-SR-VI.6.24.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: stop-non-integer-literal-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.3 SR3. The numeric literal of the marked STOP
      *> statement is not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPDEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             STOP 1.5
           END-IF
           DISPLAY "DONE".
           STOP RUN.
