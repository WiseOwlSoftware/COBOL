      *>--- conformance-case
      *> id: r85-perform-paragraph-of-contained-program-control
      *> rules: [1985-GR-VI.6.21.4-13]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-perform-paragraph-of-contained-program: the
      *> paragraph is one of the same program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PAC.
       PROCEDURE DIVISION.
       M.
           PERFORM OUTER-P.
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PA1.
       PROCEDURE DIVISION.
       M.
           EXIT PROGRAM.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM OWN85PA1.
       END PROGRAM OWN85PAC.
