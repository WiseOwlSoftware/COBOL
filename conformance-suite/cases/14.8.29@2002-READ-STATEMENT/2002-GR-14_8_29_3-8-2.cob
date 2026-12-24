      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-8-2
      *> rules: [2002-GR-14.8.29.3-8, 2014-GR-14.9.29.3-9]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-24, 2002-B.3-28, 2014-A.3-26, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR8 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB346RT4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "pb346rt4-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RA-RRN
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RA-ST.
           SELECT RB ASSIGN TO "pb346rt4-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RB-RRN
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS RB-ST.
           SELECT SA ASSIGN TO "pb346rt4-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SA-ST.
           SELECT SB ASSIGN TO "pb346rt4-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SB-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RA.
       01 RA-REC PIC X(5).
       FD RB.
       01 RB-REC PIC X(5).
       FD SA.
       01 SA-REC PIC X(5).
       FD SB.
       01 SB-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 RA-RRN   PIC 9(4).
       01 RB-RRN   PIC 9(4).
       01 RA-ST    PIC XX.
       01 RB-ST    PIC XX.
       01 SA-ST    PIC XX.
       01 SB-ST    PIC XX.
       01 ZERO-N   PIC S9(4) VALUE 0.
       01 NEG-N    PIC S9(4) VALUE -3.
       01 POS-N    PIC S9(4) VALUE 2.
       01 ZERO-SEC PIC S9(4) VALUE 0.
       01 NEG-SEC  PIC S9(4) VALUE -5.
       01 POS-SEC  PIC S9(4) VALUE 30.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM SEED-FILES
           OPEN I-O RA
           OPEN I-O RB
           MOVE 1 TO RA-RRN
           READ RA WITH LOCK
               INVALID KEY DISPLAY "R2-SEED-INVALID"
           END-READ
           DISPLAY "R2LOCK=" RA-ST
           MOVE 1 TO RB-RRN
           READ RB INVALID KEY CONTINUE END-READ
           DISPLAY "R2NONE=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY ZERO-N TIMES INVALID KEY CONTINUE END-READ
           DISPLAY "R2T0=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY NEG-N TIMES INVALID KEY CONTINUE END-READ
           DISPLAY "R2TNEG=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY POS-N TIMES INVALID KEY CONTINUE END-READ
           DISPLAY "R2T2=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY FOR ZERO-SEC SECONDS
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "R2S0=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY FOR NEG-SEC SECONDS
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "R2SNEG=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY FOR POS-SEC SECONDS
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "R2S30=" RB-ST
           MOVE 1 TO RB-RRN
           READ RB RETRY FOREVER INVALID KEY CONTINUE END-READ
           DISPLAY "R2FVR=" RB-ST
           UNLOCK RA RECORDS
           MOVE 1 TO RB-RRN
           READ RB INVALID KEY CONTINUE END-READ
           DISPLAY "R2FREE=" RB-ST " " RB-REC
           CLOSE RA
           CLOSE RB
           OPEN INPUT SA
           OPEN INPUT SB
           READ SA NEXT RECORD WITH LOCK
               AT END DISPLAY "S1-SEED-EOF"
           END-READ
           DISPLAY "S1LOCK=" SA-ST
           READ SB NEXT RECORD AT END CONTINUE END-READ
           DISPLAY "S1NONE=" SB-ST
           READ SB NEXT RECORD RETRY ZERO-N TIMES
               AT END CONTINUE
           END-READ
           DISPLAY "S1T0=" SB-ST
           READ SB NEXT RECORD RETRY POS-N TIMES
               AT END CONTINUE
           END-READ
           DISPLAY "S1T2=" SB-ST
           READ SB NEXT RECORD RETRY FOR ZERO-SEC SECONDS
               AT END CONTINUE
           END-READ
           DISPLAY "S1S0=" SB-ST
           READ SB NEXT RECORD RETRY FOR NEG-SEC SECONDS
               AT END CONTINUE
           END-READ
           DISPLAY "S1SNEG=" SB-ST
           READ SB NEXT RECORD RETRY FOR POS-SEC SECONDS
               AT END CONTINUE
           END-READ
           DISPLAY "S1S30=" SB-ST
           READ SB NEXT RECORD RETRY FOREVER
               AT END CONTINUE
           END-READ
           DISPLAY "S1FVR=" SB-ST
           UNLOCK SA RECORDS
           READ SB NEXT RECORD AT END CONTINUE END-READ
           DISPLAY "S1FREE=" SB-ST " " SB-REC
           CLOSE SA
           CLOSE SB
           STOP RUN.
       SEED-FILES.
           OPEN OUTPUT RA
           MOVE 1 TO RA-RRN
           MOVE "RREC1" TO RA-REC
           WRITE RA-REC
           MOVE 2 TO RA-RRN
           MOVE "RREC2" TO RA-REC
           WRITE RA-REC
           CLOSE RA
           OPEN OUTPUT SA
           MOVE "SREC1" TO SA-REC
           WRITE SA-REC
           MOVE "SREC2" TO SA-REC
           WRITE SA-REC
           CLOSE SA.
