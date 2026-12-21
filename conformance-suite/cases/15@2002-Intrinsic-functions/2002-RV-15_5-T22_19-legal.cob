      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_19-legal
      *> rules: [2002-RV-15.5-T22.19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 19 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EXCEPTION-FILE-N takes no argument at 2002 (§2002:15.24.1), so
      *> the '(' after the name is a reference modifier (§2002:8.4.2.2.2
      *> SR4; kb/Work PB7258).  The function reports the LAST EXCEPTION
      *> STATUS, which is set only where checking for the condition is
      *> enabled (§2002:14.5.12.1), and a TURN directive enables it
      *> (§2002:7.2.19.3 GR4), so the program turns EC-I-O checking on.  The
      *> condition is the at end of a READ with no AT END phrase (I-O
      *> status '10', non-fatal), so control returns after the
      *> declarative (§2002:14.8.45.3 GR7).  The draft opened a missing
      *> file (status '35', fatal) with checking off, where the function
      *> returns two national zeros (§2002:15.24.2 RV1a).
      *> DERIVATION.  (1:2) of EXCEPTION-FILE-N is N"10".
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFILEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "EMPTYFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INFILE.
       IO-ERR-PARA.
           MOVE "Y" TO WS-FLAG.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT INFILE
           CLOSE INFILE
           OPEN INPUT INFILE
           READ INFILE
           DISPLAY "STATUS " WS-STAT
           IF WS-FLAG = "Y"
               DISPLAY "DECLARATIVE RAN"
           END-IF
           IF FUNCTION EXCEPTION-FILE-N (1:2) = N"10"
               DISPLAY "EXCEPTION-FILE-N STATUS 10"
           ELSE
               DISPLAY "EXCEPTION-FILE-N WRONG"
           END-IF
           CLOSE INFILE
           STOP RUN.
