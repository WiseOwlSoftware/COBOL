      *>--- conformance-case
      *> id: 2002-GR-8_6_2-p3
      *> rules: [2002-GR-8.6.2-p3, 2014-GR-8.6.2-p1, 2014-GR-8.6.2-p3,
      *>    2014-SR-8.6.2-p6, 2014-GR-8.6.2-p7, 2002-GR-8.6.2-p1,
      *>    2002-GR-8.6.2-p7, 2002-SR-8.6.2-p6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.2 p3 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SHARED-FILE ASSIGN TO "EXTFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SHARED-FILE IS EXTERNAL.
       01  SHARED-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT SHARED-FILE
           MOVE "MAINREC1" TO SHARED-REC
           WRITE SHARED-REC
           CALL "SUBP"
           CLOSE SHARED-FILE
           OPEN INPUT SHARED-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SHARED-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SHARED-REC
               END-READ
           END-PERFORM
           CLOSE SHARED-FILE
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SHARED-FILE ASSIGN TO "EXTFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SHARED-FILE IS EXTERNAL.
       01  SUB-REC PIC X(8).
       PROCEDURE DIVISION.
           MOVE "SUBREC02" TO SUB-REC
           WRITE SUB-REC
           GOBACK.
       END PROGRAM SUBP.
