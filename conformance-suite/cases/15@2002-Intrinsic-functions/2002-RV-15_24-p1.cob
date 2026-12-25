      *>--- conformance-case
      *> id: 2002-RV-15_24-p1
      *> rules: [2002-RV-15.24-p1, 2014-RV-15.26.2-1, 2014-RV-15.26-p1,
      *>    2002-GR-9.1.12-p1, 2014-GR-9.1.12-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.24 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> EXCEPTION-FILE-N returns ... the I-O status value and file-name
      *> of the file connector, if any, associated with the last
      *> exception status; last status set only with checking on; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "NOSUCHF.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       01  WS-EXC  PIC N(8) VALUE ALL N"*".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INFILE.
       IO-ERR-PARA.
           MOVE FUNCTION EXCEPTION-FILE-N TO WS-EXC
           DISPLAY WS-STAT
           IF WS-EXC(1:2) = N"35"
               DISPLAY "STATUS OK"
           ELSE
               DISPLAY "STATUS BAD"
           END-IF
           IF WS-EXC(3:6) = N"INFILE"
               DISPLAY "NAME OK"
           ELSE
               DISPLAY "NAME BAD"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN INPUT INFILE
           DISPLAY "NO DECLARATIVE"
           STOP RUN.
