      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p4-2-control
      *> rules: [2002-SR-8.4.5-p4, SR-8.4.6.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_5-p4-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERP"
           STOP RUN.
       OUT-ONLY.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       IN-MAIN.
           DISPLAY "IN"
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP-C.
