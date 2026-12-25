      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8-3-control
      *> rules: [1985-SR-X.1.3.8-3, 1985-SR-X.1.3.8-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_1_3_8-3: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15SOC.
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
           PERFORM OWN-SEC.
           EXIT PROGRAM.
       OWN-SEC SECTION.
       OWN-P.
           DISPLAY "INNER".
       END PROGRAM S15SI.
       END PROGRAM S15SOC.
