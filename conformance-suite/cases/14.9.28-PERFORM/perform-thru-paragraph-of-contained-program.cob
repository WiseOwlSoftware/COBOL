      *>--- conformance-case
      *> id: perform-thru-paragraph-of-contained-program
      *> rules: [2002-SR-14.8.27.2-12, 2014-SR-14.9.27.2-12,
      *>    SR-14.9.28.3-13, 1985-GR-VI.6.21.4-13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the program text shows where the procedure stands"}
      *> control: perform-thru-paragraph-of-contained-program-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFOUTR2.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM OUTER-P THRU INNER-P.
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINNR2.
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM PFINNR2.
       END PROGRAM PFOUTR2.
