      *>--- conformance-case
      *> id: perform-paragraph-of-contained-program-control
      *> rules: [2002-SR-14.8.27.2-11, 2014-SR-14.9.27.2-11,
      *>    SR-14.9.28.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-paragraph-of-contained-program:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFOUTER-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM OUTER-P.
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINNER.
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM PFINNER.
       END PROGRAM PFOUTER-C.
