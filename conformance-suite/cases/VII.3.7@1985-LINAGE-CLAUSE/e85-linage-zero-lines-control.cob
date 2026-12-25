      *>--- conformance-case
      *> id: e85-linage-zero-lines-control
      *> rules: [1985-GR-VII.3.7.4-2]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR2: integer-1, the number of lines of the
      *> page body, "must be greater than zero". The page body has 1
      *> line, the least the rule allows: the second line written goes
      *> to a new page, so each WRITE leaves LINAGE-COUNTER at 1. The
      *> control of e85-linage-zero-lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D7C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85D7C.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
               LINAGE IS 1 LINES.
       01  P-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  N-X PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT P.
           MOVE "ONE1" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER TO N-X.
           DISPLAY N-X.
           MOVE "TWO2" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER TO N-X.
           DISPLAY N-X.
           CLOSE P.
           STOP RUN.
