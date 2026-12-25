      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8_1-p1
      *> rules: [1985-SR-X.1.3.8.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_1_3_8_1-p1-control
      *>---
      *> §1985:X.1.3.8.1 p1: "A program-name may be referenced only by
      *> the CALL statement, the CANCEL statement, and the end program
      *> header."
      *> The marked MOVE references the program-name X1381N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X1381O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(6) VALUE "NONE".
       PROCEDURE DIVISION.
       P-1.
           CALL "X1381N".
<<         MOVE X1381N TO W-X.
           DISPLAY W-X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X1381N.
       PROCEDURE DIVISION.
       N-1.
           DISPLAY "CALLED".
           EXIT PROGRAM.
       END PROGRAM X1381N.
       END PROGRAM X1381O.
