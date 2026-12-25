      *>--- conformance-case
      *> id: 2014-RV-15_29_2-3-3
      *> rules: [2002-RV-15.27.2-3, 2014-RV-15.29.2-3, RV-15.32.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.7, A.4.11, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:15.27.2 RV3 and §2014:15.29.2 RV3: "The names of the
      *> statements are given in table 13, Procedural statements, in the
      *> column labeled 'Statement name'." §2023:15.32.3 RV3 says it of
      *> Table 12. The value has 31 characters before 2023 and 63 from
      *> it, so the program shows its first 31.
      *> ACCEPT, ALLOCATE, CANCEL, PERFORM, IF, RETURN, VALIDATE and STOP
      *> evaluate a subscript of 7 in a table of three occurrences; the
      *> implicit OPEN of a file that is not there belongs to SORT and
      *> MERGE; RELEASE is outside the range of a SORT, GENERATE,
      *> TERMINATE and INITIATE find an inactive report and a file that
      *> is not open, UNLOCK a file that is not open, INVOKE a null
      *> reference, FREE an address that no ALLOCATE statement gave. EXIT
      *> and GOBACK raise a condition in the program that calls.
      *> Fails if a name is not that of the table, or is that of another
      *> statement.
       >>TURN EC-ALL CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "t13c.srt".
           SELECT F1 ASSIGN TO "t13cno.dat".
           SELECT F2 ASSIGN TO "t13cb.dat".
           SELECT F3 ASSIGN TO "t13cc.dat".
           SELECT RPF ASSIGN TO "t13cr.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-REC.
           05 S-KEY PIC 9.
       FD  F1.
       01  F1-REC PIC 9.
       FD  F2.
       01  F2-REC PIC 9.
       FD  F3.
       01  F3-REC PIC 9.
       FD  RPF REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 STM PIC X(31).
       01 WS-T.
          05 WS-E PIC 9 OCCURS 3 TIMES VALUE 1.
       01 WS-T2.
          05 WS-X PIC X(8) OCCURS 3 TIMES VALUE "NONE".
       01 WS-I PIC 9 VALUE 7.
       01 WS-K PIC 9 VALUE 1.
       01 WS-Q USAGE POINTER.
       01 WS-O USAGE OBJECT REFERENCE.
       REPORT SECTION.
       RD  R-1.
       01  R-D TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9 SOURCE WS-I.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       H-P.
           MOVE FUNCTION EXCEPTION-STATEMENT TO STM.
           DISPLAY "[" STM "]".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           ACCEPT WS-E (WS-I) FROM DAY-OF-WEEK.
           ALLOCATE WS-E (WS-I) CHARACTERS RETURNING WS-Q.
           CANCEL WS-X (WS-I).
           PERFORM UNTIL WS-E (WS-K) = 5
               ADD 6 TO WS-K
           END-PERFORM.
           EVALUATE WS-I
               WHEN 7
                   IF WS-E (WS-I) = 1 CONTINUE END-IF
           END-EVALUATE.
           OPEN OUTPUT F2.
           MOVE 3 TO F2-REC.
           WRITE F2-REC.
           CLOSE F2.
           SORT SF ON ASCENDING KEY S-KEY USING F1 GIVING F3.
           MERGE SF ON ASCENDING KEY S-KEY USING F1 F2 GIVING F3.
           SORT SF ON ASCENDING KEY S-KEY USING F2
               OUTPUT PROCEDURE O1.
           RELEASE S-REC.
           GENERATE R-D.
           TERMINATE R-1.
           INITIATE R-1.
           UNLOCK F2 RECORDS.
           INVOKE WS-O "ABC".
           SET WS-Q TO ADDRESS OF WS-T.
           FREE WS-Q.
           VALIDATE WS-E (WS-I).
           CALL "T13CSUB".
           CALL "T13CBAK".
           STOP RUN WITH NORMAL STATUS WS-E (WS-I).
           DISPLAY "END".
           STOP RUN.
       O1.
           RETURN SF INTO WS-E (WS-I) AT END CONTINUE END-RETURN.
       END PROGRAM T13C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13CSUB.
       PROCEDURE DIVISION RAISING EC-USER-EP.
       B-P.
           EXIT PROGRAM RAISING EXCEPTION EC-USER-EP.
       END PROGRAM T13CSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13CBAK.
       PROCEDURE DIVISION RAISING EC-USER-EP.
       B-P.
           GOBACK RAISING EXCEPTION EC-USER-EP.
       END PROGRAM T13CBAK.
