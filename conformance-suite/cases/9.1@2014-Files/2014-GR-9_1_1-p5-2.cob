      *>--- conformance-case
      *> id: 2014-GR-9_1_1-p5-2
      *> rules: [2014-GR-9.1.1-p5]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.1.1 p5 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r30 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "f1s.dat" ORGANIZATION SEQUENTIAL
               FILE STATUS IS ST.
           SELECT R ASSIGN TO "f1r.dat" ORGANIZATION RELATIVE
               ACCESS DYNAMIC RELATIVE KEY RK FILE STATUS IS ST.
           SELECT X ASSIGN TO "f1x.dat" ORGANIZATION INDEXED
               ACCESS DYNAMIC RECORD KEY XK FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD S BLOCK CONTAINS 5 TO 10 CHARACTERS
           RECORD IS VARYING IN SIZE FROM 3 TO 26 DEPENDING ON L.
       01 SR PIC X(26).
       FD R BLOCK CONTAINS 5 CHARACTERS
           RECORD IS VARYING IN SIZE FROM 3 TO 26 DEPENDING ON L.
       01 RR PIC X(26).
       FD X BLOCK CONTAINS 5 CHARACTERS
           RECORD IS VARYING IN SIZE FROM 3 TO 26 DEPENDING ON L.
       01 XR.
          05 XK PIC XX.
          05 XD PIC X(24).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 L PIC 99.
       01 RK PIC 99.
       01 I PIC 99.
       01 A PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01 SZ.
          05 PIC 99 VALUE 2.
          05 PIC 99 VALUE 3.
          05 PIC 99 VALUE 26.
          05 PIC 99 VALUE 27.
          05 PIC 99 VALUE 4.
          05 PIC 99 VALUE 5.
          05 PIC 99 VALUE 10.
          05 PIC 99 VALUE 11.
       01 SZT REDEFINES SZ.
          05 Z PIC 99 OCCURS 8.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT S R X
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 8
              MOVE Z(I) TO L MOVE A TO SR WRITE SR
              DISPLAY "SW " Z(I) " " ST
              MOVE Z(I) TO L MOVE A TO RR MOVE I TO RK
              WRITE RR INVALID KEY DISPLAY "IK" END-WRITE
              DISPLAY "RW " Z(I) " " ST
              MOVE Z(I) TO L MOVE A TO XR MOVE I TO XK
              WRITE XR INVALID KEY DISPLAY "IK" END-WRITE
              DISPLAY "XW " Z(I) " " ST
           END-PERFORM
           CLOSE S R X
           OPEN I-O S R X
           PERFORM 7 TIMES
             MOVE 1 TO L MOVE SPACES TO SR
             READ S AT END DISPLAY "END" END-READ
             IF ST = "00" DISPLAY "S " ST " " L " " SR(1:L) END-IF
             IF ST = "00" AND L = 26
               MOVE 25 TO L MOVE ALL "z" TO SR REWRITE SR
               DISPLAY "RW25 " ST
             END-IF
           END-PERFORM
           PERFORM 7 TIMES
             MOVE 1 TO L
             READ R NEXT AT END DISPLAY "END" END-READ
             IF ST = "00" DISPLAY "R " RK " " L " " RR(1:L) END-IF
           END-PERFORM
           PERFORM 7 TIMES
             MOVE 1 TO L
             READ X NEXT AT END DISPLAY "END" END-READ
             IF ST = "00" DISPLAY "X " L " " XR(1:L) END-IF
           END-PERFORM
           MOVE 2 TO L MOVE 2 TO RK MOVE A TO RR REWRITE RR
           DISPLAY "RRW2 " ST
           MOVE 27 TO L REWRITE RR
           DISPLAY "RRW27 " ST
           MOVE 26 TO L REWRITE RR
           DISPLAY "RRW26 " ST
           MOVE 27 TO L MOVE "02" TO XK REWRITE XR
           DISPLAY "XRW27 " ST
           MOVE 26 TO L MOVE A TO XR MOVE "02" TO XK REWRITE XR
           DISPLAY "XRW26 " ST
           MOVE 2 TO RK READ R DISPLAY L " " RR(1:L)
           MOVE "02" TO XK READ X DISPLAY L " " XR(1:L)
           CLOSE S R X
           STOP RUN.
