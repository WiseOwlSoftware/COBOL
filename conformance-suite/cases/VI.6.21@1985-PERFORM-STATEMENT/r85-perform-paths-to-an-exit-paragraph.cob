      *>--- conformance-case
      *> id: r85-perform-paths-to-an-exit-paragraph
      *> rules: [1985-GR-VI.6.21.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR8: "In particular, GO TO and PERFORM
      *> statements may occur between procedure-name-1 and the end of
      *> procedure-name-2. If there are two or more logical paths to
      *> the return point, then procedure-name-2 may be the name of a
      *> paragraph consisting of the EXIT statement, to which all of
      *> these paths must lead."
      *> For "SHORT" the range is left by GO TO W-EXIT, for "LONG"
      *> control performs SUB, goes on through W2 and reaches W-EXIT
      *> behind it. Both paths return to the statement behind the
      *> PERFORM statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PFEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(5).
       PROCEDURE DIVISION.
       P1.
           MOVE "SHORT" TO X.
           PERFORM W1 THRU W-EXIT.
           DISPLAY "BACK 1".
           MOVE "LONG" TO X.
           PERFORM W1 THRU W-EXIT.
           DISPLAY "BACK 2".
           STOP RUN.
       W1.
           DISPLAY "W1 " X.
           IF X = "SHORT" GO TO W-EXIT.
           PERFORM SUB.
       W2.
           DISPLAY "W2".
       W-EXIT.
           EXIT.
       SUB.
           DISPLAY "SUB".
