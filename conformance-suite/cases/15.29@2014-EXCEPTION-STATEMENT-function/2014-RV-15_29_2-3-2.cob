      *>--- conformance-case
      *> id: 2014-RV-15_29_2-3-2
      *> rules: [2014-RV-15.29.2-3]
      *> accept: [2014]
      *> requires: [2014-A.3-25, 2014-A.3-29, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.29.2 RV3 (EXCEPTION-STATEMENT function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON WITH LOCATION
       >>TURN EC-I-O CHECKING ON WITH LOCATION
       >>TURN EC-USER CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "t13b.dat"
               ORGANIZATION INDEXED ACCESS DYNAMIC
               RECORD KEY F-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05 F-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 3 TIMES ASCENDING KEY IS WS-E
             INDEXED BY WX.
       01 WS-U.
          05 WS-K PIC 9 OCCURS 3 TIMES.
       01 WS-I PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "[" FUNCTION EXCEPTION-STATEMENT "]".
           RESUME AT NEXT STATEMENT.
       I SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       I-P.
           DISPLAY "[" FUNCTION EXCEPTION-STATEMENT "]".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET WX TO 1.
           SEARCH WS-E WHEN WS-E (WS-I) = 1 CONTINUE END-SEARCH.
           SEARCH ALL WS-E WHEN WS-E (WX) = WS-K (WS-I) CONTINUE
           END-SEARCH.
           CLOSE F.
           READ F NEXT.
           WRITE F-REC.
           REWRITE F-REC.
           DELETE F RECORD.
           START F KEY IS > F-KEY.
           OPEN OUTPUT F.
           OPEN OUTPUT F.
           CLOSE F.
           RAISE EXCEPTION EC-USER-AB.
           DISPLAY "[" FUNCTION EXCEPTION-STATEMENT "]".
           DISPLAY "END".
           STOP RUN.
