      *>--- conformance-case
      *> id: 2014-GR-14_9_29_3-13
      *> rules: [2014-GR-14.9.29.3-13]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.29.3 GR13 (READ statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
