      *>--- conformance-case
      *> id: r85-perform-paragraph-of-contained-program
      *> rules: [1985-GR-VI.6.21.4-13, 1985-SR-X.1.3.8-2,
      *>    1985-SR-IV.6.4.1.2-p1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-perform-paragraph-of-contained-program-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR13: "Procedure-name-1 and procedure-name-2
      *> must not name sections or paragraphs in any other program in
      *> the run unit, irrespective of whether or not the other program
      *> contains or is contained within the program which includes the
      *> PERFORM statement."
      *> INNER-P is a paragraph of the contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PA.
       PROCEDURE DIVISION.
       M.
<<         PERFORM INNER-P.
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
       END PROGRAM OWN85PA.
