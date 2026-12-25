      *>--- conformance-case
      *> id: 2014-GR-14_9_29_3-13
      *> rules: [2014-GR-14.9.29.3-13, 2014-GR-14.9.29.3-22,
      *>    2002-GR-14.8.29.3-12, 2002-GR-14.8.29.3-21]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.29.3 GR13c (§2002:14.8.29.3 GR12c), of
      *> imperative-statement-2, and GR22b (§2002:14.8.29.3 GR21b), of
      *> imperative-statement-1: "If a procedure branching or
      *> conditional statement that causes explicit transfer of control
      *> is executed, control is transferred in accordance with the
      *> rules" for that statement.
      *> GO TO leaves the READ statement from NOT AT END, from AT END
      *> and from NOT INVALID KEY; EXIT PERFORM leaves it from NOT
      *> INVALID KEY. No target is the statement or the paragraph that
      *> comes next.
      *> Fails if control goes to the end of the READ statement, which
      *> displays FELL THROUGH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTO13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "goto13.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT X ASSIGN TO "goto13x.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK FILE STATUS IS XS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(3).
       FD X.
       01 XR.
          05 XK PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 XS PIC XX.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT F
           MOVE "AAA" TO R
           WRITE R
           CLOSE F
           OPEN OUTPUT X
           MOVE "K01" TO XK
           WRITE XR
           CLOSE X
           OPEN INPUT F
           OPEN INPUT X
           READ F
               AT END DISPLAY "AT END WRONG"
               NOT AT END
                   DISPLAY "SEQ " R
                   GO TO P-3
           END-READ
           DISPLAY "FELL THROUGH 1".
       P-2.
           DISPLAY "P-2 WRONG".
       P-3.
           READ F
               AT END
                   DISPLAY "END " FS
                   GO TO P-5
               NOT AT END DISPLAY "NOT AT END WRONG"
           END-READ
           DISPLAY "FELL THROUGH 2".
       P-4.
           DISPLAY "P-4 WRONG".
       P-5.
           MOVE "K01" TO XK
           READ X
               INVALID KEY DISPLAY "INVALID WRONG"
               NOT INVALID KEY
                   DISPLAY "KEY " XK
                   GO TO P-7
           END-READ
           DISPLAY "FELL THROUGH 3".
       P-6.
           DISPLAY "P-6 WRONG".
       P-7.
           PERFORM UNTIL N = 1
               MOVE "K01" TO XK
               READ X
                   NOT INVALID KEY
                       DISPLAY "LOOP"
                       EXIT PERFORM
               END-READ
               MOVE 1 TO N
               DISPLAY "FELL THROUGH 4"
           END-PERFORM
           CLOSE F
           CLOSE X
           DISPLAY "DONE"
           STOP RUN.
