      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p2
      *> rules: [2002-GR-9.1.15-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.15 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKMR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "LCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KA
               LOCK MODE IS AUTOMATIC
                   WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-FA.
           SELECT FB ASSIGN TO "LCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KB
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-FB.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC PIC X(10).
       FD  FB.
       01  FB-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FA PIC XX.
       01  WS-FB PIC XX.
       01  WS-KA PIC 9(4).
       01  WS-KB PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA
           MOVE 1 TO WS-KA
           MOVE "AAAAAAAAAA" TO FA-REC
           WRITE FA-REC
           MOVE 2 TO WS-KA
           MOVE "BBBBBBBBBB" TO FA-REC
           WRITE FA-REC
           CLOSE FA
           OPEN I-O FA
           OPEN INPUT FB
           READ FA NEXT RECORD
           READ FA NEXT RECORD
           MOVE 1 TO WS-KB
           READ FB
           DISPLAY "LOCKED " WS-FB
           UNLOCK FA
           READ FB
           DISPLAY "FREED " WS-FB
           CLOSE FB
           CLOSE FA
           STOP RUN.
