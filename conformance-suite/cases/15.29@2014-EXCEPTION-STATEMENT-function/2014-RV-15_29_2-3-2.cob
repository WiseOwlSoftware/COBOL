      *>--- conformance-case
      *> id: 2014-RV-15_29_2-3-2
      *> rules: [2002-RV-15.27.2-3, 2014-RV-15.29.2-3, RV-15.32.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-35, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.27.2 RV3 and §2014:15.29.2 RV3: "The names of the
      *> statements are given in table 13, Procedural statements, in the
      *> column labeled 'Statement name'." §2023:15.32.3 RV3 says it of
      *> Table 12. The value has 31 characters before 2023 and 63 from
      *> it, so the program shows its first 31.
      *> A subscript of 7 in a table of three occurrences is evaluated by
      *> SEARCH and by SEARCH ALL. The statements of a file that is not
      *> open, and the second OPEN of an open one, have the I-O status
      *> 41, 42, 47, 48 or 49, each an EC-I-O condition. RAISE names its
      *> own condition.
      *> Fails if a name is not that of the table, or is that of another
      *> statement.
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
       01 STM PIC X(31).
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
           MOVE FUNCTION EXCEPTION-STATEMENT TO STM.
           DISPLAY "[" STM "]".
           RESUME AT NEXT STATEMENT.
       I SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       I-P.
           MOVE FUNCTION EXCEPTION-STATEMENT TO STM.
           DISPLAY "[" STM "]".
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
           MOVE FUNCTION EXCEPTION-STATEMENT TO STM.
           DISPLAY "[" STM "]".
           DISPLAY "END".
           STOP RUN.
