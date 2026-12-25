      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8-2-control
      *> rules: [1985-SR-X.1.3.8-2, 1985-SR-X.1.3.8-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_1_3_8-2: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15POC.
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
           PERFORM OWN-P.
           EXIT PROGRAM.
       OWN-SEC SECTION.
       OWN-P.
           DISPLAY "INNER".
       END PROGRAM S15PI.
       END PROGRAM S15POC.
