      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8_1-p1-control
      *> rules: [1985-SR-X.1.3.8.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_1_3_8_1-p1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X1381OC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(6) VALUE "NONE".
       PROCEDURE DIVISION.
       P-1.
           CALL "X1381N".
           MOVE "X1381N" TO W-X.
           DISPLAY W-X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X1381N.
       PROCEDURE DIVISION.
       N-1.
           DISPLAY "CALLED".
           EXIT PROGRAM.
       END PROGRAM X1381N.
       END PROGRAM X1381OC.
