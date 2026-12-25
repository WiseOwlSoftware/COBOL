      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-2-ok
      *> rules: [1985-SR-X.5.2.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_5_2_3-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALID-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PROG PIC X(8) VALUE "CALIDS-C".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL WS-PROG.
           STOP RUN.
       END PROGRAM CALID-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALIDS-C.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALIDS-C.
