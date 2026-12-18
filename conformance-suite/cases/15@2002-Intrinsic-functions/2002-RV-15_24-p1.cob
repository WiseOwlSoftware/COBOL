      *>--- conformance-case
      *> id: 2002-RV-15_24-p1
      *> rules: [2002-RV-15.24-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.24 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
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
           MOVE FUNCTION EXCEPTION-FILE-N TO WS-EXC.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN INPUT INFILE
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
