      *>--- conformance-case
      *> id: perform-paragraph-of-contained-program
      *> rules: [2002-SR-14.8.27.2-11, 2014-SR-14.9.27.2-11,
      *>    SR-14.9.28.3-12, 2002-SR-14.3-p1, 2014-SR-14.4-p1,
      *>    SR-14.4.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform-paragraph-of-contained-program-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFOUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM INNER-P.
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINNER.
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM PFINNER.
       END PROGRAM PFOUTER.
