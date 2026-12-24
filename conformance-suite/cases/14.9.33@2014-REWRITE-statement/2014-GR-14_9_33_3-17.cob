      *>--- conformance-case
      *> id: 2014-GR-14_9_33_3-17
      *> rules: [2014-GR-14.9.33.3-17]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.3-29, 2014-A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.3 GR17 (REWRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWG17.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT K ASSIGN TO "rwg17r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS.
           SELECT X ASSIGN TO "rwg17x.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS XK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD K RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON KL.
       01 KR PIC X(6).
       FD X RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON XL.
       01 XR.
          05 XK PIC X.
          05 XD PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9 VALUE 1.
       01 KL PIC 9.
       01 XL PIC 9.
       01 W3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT K X
           MOVE 4 TO KL XL
           MOVE "KEEP" TO KR
           WRITE KR INVALID KEY CONTINUE END-WRITE
           MOVE "AEEP" TO XR
           WRITE XR INVALID KEY CONTINUE END-WRITE
           CLOSE K X
           OPEN I-O K X
           MOVE 3 TO KL XL
           REWRITE FILE K FROM W3
               INVALID KEY CONTINUE
           END-REWRITE
           DISPLAY "R3 " FS
           PERFORM SHOW-K
           MOVE 5 TO KL
           REWRITE FILE K FROM "LMNOP"
               INVALID KEY CONTINUE
           END-REWRITE
           DISPLAY "R5 " FS
           PERFORM SHOW-K
           REWRITE FILE X FROM W3
               INVALID KEY CONTINUE
           END-REWRITE
           DISPLAY "X3 " FS
           PERFORM SHOW-X
           MOVE 5 TO XL
           REWRITE FILE X FROM "AMNOP"
               INVALID KEY CONTINUE
           END-REWRITE
           DISPLAY "X5 " FS
           PERFORM SHOW-X
           CLOSE K X
           STOP RUN.
       SHOW-K.
           MOVE 0 TO KL
           READ K INVALID KEY CONTINUE END-READ
           IF KL = 3 OR KL = 5
               DISPLAY "[" KR(1:KL) "]"
           ELSE
               DISPLAY "WRONG LENGTH"
           END-IF.
       SHOW-X.
           MOVE 0 TO XL
           MOVE "A" TO XK
           READ X INVALID KEY CONTINUE END-READ
           IF XL = 3 OR XL = 5
               DISPLAY "[" XR(1:XL) "]"
           ELSE
               DISPLAY "WRONG LENGTH"
           END-IF.
