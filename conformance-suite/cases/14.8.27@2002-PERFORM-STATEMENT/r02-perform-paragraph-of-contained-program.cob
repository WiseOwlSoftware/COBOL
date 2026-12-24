      *>--- conformance-case
      *> id: r02-perform-paragraph-of-contained-program
      *> rules: [2002-SR-14.8.27.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR11: "Procedure-name-1 shall be the name of
      *> either a paragraph or a section in the same source element as
      *> that in which the PERFORM statement is specified."
      *> INNER-P is a paragraph of the contained program, another
      *> source element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02PA.
       PROCEDURE DIVISION.
       M.
           PERFORM INNER-P.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02PA1.
       PROCEDURE DIVISION.
       M.
           EXIT PROGRAM.
       INNER-P.
           DISPLAY "INNER".
       END PROGRAM OWN02PA1.
       END PROGRAM OWN02PA.
