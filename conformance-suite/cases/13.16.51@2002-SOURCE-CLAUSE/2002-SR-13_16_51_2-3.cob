      *>--- conformance-case
      *> id: 2002-SR-13_16_51_2-3
      *> rules: [SR-13.18.53.3-3, 2002-SR-13.16.51.2-3,
      *>    2014-SR-13.18.53.2-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.51.2 SR3 (SOURCE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.53.3 SR3 keeps the rule. Fails if ROUNDED is
      *> refused after an expression: 10 / 4 is 3 with it and 2 without,
      *> 7 / 4 is 1.8 and 1.7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "SRCRNDRP".
           SELECT IFILE ASSIGN TO "SRCRNDRP".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       FD  IFILE.
       01  IREC PIC X(20).
       WORKING-STORAGE SECTION.
       01  W-A   PIC 99 VALUE 7.
       01  W-B   PIC 99 VALUE 4.
       01  W-C   PIC 99 VALUE 10.
       01  W-EOF PIC X VALUE "N".
       01  W-FND PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 1 PIC 9 SOURCE IS W-C / W-B ROUNDED.
           05  COLUMN 3 PIC 9.9 SOURCE IS W-A / W-B ROUNDED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RFILE
           OPEN INPUT IFILE
           PERFORM UNTIL W-EOF = "Y" OR W-FND = "Y"
               READ IFILE
                   AT END
                       MOVE "Y" TO W-EOF
                   NOT AT END
                       IF IREC(1:1) IS NUMERIC
                           MOVE "Y" TO W-FND
                           DISPLAY "ROUNDED=" IREC(1:1)
                           DISPLAY "EDITED=" IREC(3:3)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
