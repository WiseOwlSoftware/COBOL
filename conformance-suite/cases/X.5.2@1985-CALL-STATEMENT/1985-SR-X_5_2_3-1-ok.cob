      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-1-ok
      *> rules: [1985-SR-X.5.2.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_5_2_3-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALNUM-C.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CALNUMS-C".
           STOP RUN.
       END PROGRAM CALNUM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALNUMS-C.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALNUMS-C.
