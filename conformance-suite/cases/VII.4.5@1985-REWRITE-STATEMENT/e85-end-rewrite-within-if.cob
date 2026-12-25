      *>--- conformance-case
      *> id: e85-end-rewrite-within-if
      *> rules: [1985-GR-VII.4.5.4-9]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.5.4 GR9: "The END-REWRITE phrase delimits the
      *> scope of the REWRITE statement." It stands within an IF
      *> statement, whose ELSE phrase follows: END-REWRITE ends the
      *> REWRITE and not the IF, so the DISPLAY after it still belongs
      *> to the first branch. The REWRITE of a sequential file runs in
      *> one execution and is skipped in the other. A compiler that
      *> lets END-REWRITE end the IF finds no IF for the ELSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A16.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "E85A16.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  S.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  SW PIC X.
       01  W PIC X(4) VALUE "NEW1".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT S.
           MOVE "OLD1" TO R.
           WRITE R.
           CLOSE S.
           OPEN I-O S.
           READ S AT END DISPLAY "EARLY END".
           MOVE "N" TO SW.
           PERFORM P2.
           MOVE "Y" TO SW.
           PERFORM P2.
           CLOSE S.
           OPEN INPUT S.
           READ S AT END DISPLAY "EARLY END".
           DISPLAY "RECORD " R.
           CLOSE S.
           STOP RUN.
       P2.
           IF SW = "Y"
               REWRITE R FROM W END-REWRITE
               DISPLAY "FIRST BRANCH"
           ELSE
               DISPLAY "ELSE BRANCH"
           END-IF.
           DISPLAY "AFTER IF".
