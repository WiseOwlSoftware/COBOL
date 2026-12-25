      *>--- conformance-case
      *> id: 1985-SR-X_5_3_3-1-ok
      *> rules: [1985-SR-X.5.3.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_5_3_3-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANNUM-C.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CANNUMS-C".
           CANCEL "CANNUMS-C".
           STOP RUN.
       END PROGRAM CANNUM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANNUMS-C.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CANNUMS-C.
