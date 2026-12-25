      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8-3
      *> rules: [1985-SR-X.1.3.8-3, 1985-SR-X.1.3.8-p2,
      *>    1985-SR-IV.4.3.8.1-3, 1985-SR-IV.4.3.8.1-L2.6,
      *>    1985-GR-VI.6.21.4-13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85],
      *>    why: "the program text shows where the procedure stands"}
      *> control: 1985-SR-X_1_3_8-3-control
      *>---
      *> §1985:X.1.3.8 p2: "may be referenced only by statements and
      *> entries in that program in which the user-defined word is
      *> declared"
      *> The contained program performs a section-name of the program
      *> that contains it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15SO.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-P.
           CALL "S15SI".
           STOP RUN.
       OUT-SEC SECTION.
       OUT-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15SI.
       PROCEDURE DIVISION.
       IN-SEC SECTION.
       IN-P.
<<         PERFORM OUT-SEC.
           EXIT PROGRAM.
       OWN-SEC SECTION.
       OWN-P.
           DISPLAY "INNER".
       END PROGRAM S15SI.
       END PROGRAM S15SO.
