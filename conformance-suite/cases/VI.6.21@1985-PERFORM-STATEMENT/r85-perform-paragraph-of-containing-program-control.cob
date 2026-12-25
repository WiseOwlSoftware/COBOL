      *>--- conformance-case
      *> id: r85-perform-paragraph-of-containing-program-control
      *> rules: [1985-GR-VI.6.21.4-13]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-perform-paragraph-of-containing-program:
      *> the paragraph is one of the same program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PBC.
       PROCEDURE DIVISION.
       M.
           CALL "OWN85PB1".
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PB1.
       PROCEDURE DIVISION.
       M.
           PERFORM INNER-P.
           EXIT PROGRAM.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM OWN85PB1.
       END PROGRAM OWN85PBC.
