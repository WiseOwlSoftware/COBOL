      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8-2
      *> rules: [1985-SR-X.1.3.8-2, 1985-SR-X.1.3.8-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_1_3_8-2-control
      *>---
      *> §1985:X.1.3.8 p2: "may be referenced only by statements and
      *> entries in that program in which the user-defined word is
      *> declared"
      *> The contained program performs a paragraph-name of the program
      *> that contains it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15PO.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-P.
           CALL "S15PI".
           STOP RUN.
       OUT-SEC SECTION.
       OUT-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15PI.
       PROCEDURE DIVISION.
       IN-SEC SECTION.
       IN-P.
<<         PERFORM OUT-P.
           EXIT PROGRAM.
       OWN-SEC SECTION.
       OWN-P.
           DISPLAY "INNER".
       END PROGRAM S15PI.
       END PROGRAM S15PO.
