      *>--- conformance-case
      *> id: perform-thru-paragraph-of-contained-program-control
      *> rules: [2002-SR-14.8.27.2-12, 2014-SR-14.9.27.2-12,
      *>    SR-14.9.28.3-13, 1985-GR-VI.6.21.4-13]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-thru-paragraph-of-contained-program:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFOUTR2-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM OUTER-P.
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINNR2.
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM PFINNR2.
       END PROGRAM PFOUTR2-C.
