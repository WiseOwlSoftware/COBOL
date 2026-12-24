      *>--- conformance-case
      *> id: r85-perform-paragraph-of-contained-program
      *> rules: [1985-GR-VI.6.21.4-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.21.4 GR13: "Procedure-name-1 and procedure-name-2
      *> must not name sections or paragraphs in any other program in
      *> the run unit, irrespective of whether or not the other program
      *> contains or is contained within the program which includes the
      *> PERFORM statement."
      *> The containing program performs a paragraph of the program it
      *> contains.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PA.
       PROCEDURE DIVISION.
       M.
           PERFORM INNER-P.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PA1.
       PROCEDURE DIVISION.
       M.
           EXIT PROGRAM.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM OWN85PA1.
       END PROGRAM OWN85PA.
