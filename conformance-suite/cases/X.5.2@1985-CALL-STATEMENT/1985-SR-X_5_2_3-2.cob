      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-2
      *> rules: [1985-SR-X.5.2.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_5_2_3-2-ok
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR2: identifier-1 shall be defined as an
      *> alphanumeric data item such that its value can be a
      *> program-name. WS-PROG is numeric. The control makes it
      *> alphanumeric, holding the name of the program. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PROG PIC 9(8) VALUE 12345678.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL WS-PROG.
           STOP RUN.
       END PROGRAM CALID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALIDS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALIDS.
