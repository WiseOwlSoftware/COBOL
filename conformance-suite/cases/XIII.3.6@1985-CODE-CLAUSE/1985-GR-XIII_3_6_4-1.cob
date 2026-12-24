      *>--- conformance-case
      *> id: 1985-GR-XIII_3_6_4-1
      *> rules: [1985-GR-XIII.3.6.4-1]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.6.4 GR1 (THE CODE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The implementor defines the report writer logical record
      *> structure (XIII.3.2.4 GR2), so the test does not read whole
      *> records: it reads the file one character at a time and counts
      *> how often the seven characters ABHELLO stand together, the
      *> code in positions 1 and 2 and the print line from COLUMN 1
      *> right after it. Two lines are generated: 2. A line with no
      *> code, one with the code elsewhere and one not written all
      *> give less.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTDATA.
           SELECT IN-FILE ASSIGN TO RPTDATA.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 22 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LAST PIC X(7) VALUE SPACES.
       01  WS-SHIFT PIC X(6).
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-CHARACTER
               END-READ
           END-PERFORM.
           CLOSE IN-FILE.
           MOVE WS-N TO WS-N-E.
           DISPLAY "LINES " WS-N-E.
           STOP RUN.
       TAKE-CHARACTER.
           MOVE WS-LAST(2:6) TO WS-SHIFT.
           MOVE WS-SHIFT TO WS-LAST.
           MOVE IN-REC TO WS-LAST(7:1).
           IF WS-LAST = "ABHELLO"
               ADD 1 TO WS-N
           END-IF.
