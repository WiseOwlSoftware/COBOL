      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-p1-control
      *> rules: [2002-SR-8.4.5.2-p1, 2014-SR-8.4.5.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_5_2-p1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP-C.
       PROCEDURE DIVISION.
           CALL "INNERA"
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERA.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           EXIT PROGRAM.
       END PROGRAM INNERA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERB.
       PROCEDURE DIVISION.
           EXIT PROGRAM.
       END PROGRAM INNERB.
       END PROGRAM OUTERP-C.
