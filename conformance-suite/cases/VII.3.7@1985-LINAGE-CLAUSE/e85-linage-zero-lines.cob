      *>--- conformance-case
      *> id: e85-linage-zero-lines
      *> rules: [1985-GR-VII.3.7.4-2]
      *> flag: {kind: syntax, at: [85], why: "the integer is written in the clause"}
      *> control: e85-linage-zero-lines-control
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR2: integer-1, the number of lines of the
      *> page body, "must be greater than zero". The page body has 0
      *> lines. The line marked << is the violation; the control
      *> e85-linage-zero-lines-control has a legal one there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D7F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85D7F.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
<<             LINAGE IS 0 LINES.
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
