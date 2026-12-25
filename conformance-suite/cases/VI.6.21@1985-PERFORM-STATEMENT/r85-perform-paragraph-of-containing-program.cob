      *>--- conformance-case
      *> id: r85-perform-paragraph-of-containing-program
      *> rules: [1985-GR-VI.6.21.4-13]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-perform-paragraph-of-containing-program-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR13: "Procedure-name-1 and procedure-name-2
      *> must not name sections or paragraphs in any other program in
      *> the run unit, irrespective of whether or not the other program
      *> contains or is contained within the program which includes the
      *> PERFORM statement."
      *> OUTER-P is a paragraph of the containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PB.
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
<<         PERFORM OUTER-P.
           EXIT PROGRAM.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM OWN85PB1.
       END PROGRAM OWN85PB.
