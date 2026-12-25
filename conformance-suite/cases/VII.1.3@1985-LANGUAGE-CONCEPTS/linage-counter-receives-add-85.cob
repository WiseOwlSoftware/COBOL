      *>--- conformance-case
      *> id: linage-counter-receives-add-85
      *> rules: [1985-GR-VII.1.3.7-p1, 1985-GR-VII.3.7.4-9]
      *> flag: {kind: syntax, at: [85], why: "the receiving item of the ADD is named in the program"}
      *> control: 1985-GR-VII_1_3_7-p1-control
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.7 p1 and §1985:VII.3.7.4 GR9b: "LINAGE-COUNTER
      *> may be referenced only in Procedure Division statements;
      *> however, only the input-output control system may change the
      *> value of LINAGE-COUNTER." An ADD statement has the register as
      *> its receiving item. The line marked << is the violation; the
      *> control 1985-GR-VII_1_3_7-p1-control has a legal reference
      *> there. Fails if only the receiving item of a MOVE statement is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85LCADD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85LCADD.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 20 LINES.
       01  P-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 5.
       01  N-X PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT P.
           MOVE "BODY" TO P-R.
           WRITE P-R BEFORE ADVANCING 2 LINES.
<<         ADD 1 TO LINAGE-COUNTER.
           CLOSE P.
           MOVE N TO N-X.
           DISPLAY N-X.
           STOP RUN.
