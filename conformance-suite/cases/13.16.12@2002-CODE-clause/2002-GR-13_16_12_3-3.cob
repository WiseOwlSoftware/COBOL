      *>--- conformance-case
      *> id: 2002-GR-13_16_12_3-3
      *> rules: [2002-GR-13.16.12.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.3 GR3 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Under 2002, what record size and layout (where the CODE
      *> characters sit) does a report file have? Can a second FD with
      *> different record attributes read it back without an OPEN
      *> failure (status 39)? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEEVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT INFILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       FD  INFILE
           RECORD VARYING IN SIZE FROM 1 TO 132 CHARACTERS
               DEPENDING ON WS-LEN.
       01  IN-REC              PIC X(132).
       WORKING-STORAGE SECTION.
       01  WS-CODE             PIC XX VALUE "Q1".
       01  WS-LEN              PIC 9(4) VALUE 0.
       01  WS-EOF              PIC X VALUE "N".
       01  C1                  PIC 9(4) VALUE 0.
       01  C2                  PIC 9(4) VALUE 0.
       01  C3                  PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD  RPT
           CODE WS-CODE.
       01  DTL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 10 PIC X(3) VALUE "DTL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           MOVE "Q1" TO WS-CODE
           GENERATE DTL
           MOVE "Q2" TO WS-CODE
           GENERATE DTL
           TERMINATE RPT
           CLOSE RFILE
           OPEN INPUT INFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ INFILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       PERFORM CHECK-REC
               END-READ
           END-PERFORM
           CLOSE INFILE
           STOP RUN.
       CHECK-REC.
           MOVE 0 TO C1 C2 C3
           IF WS-LEN > 0
               INSPECT IN-REC (1:WS-LEN) TALLYING
                   C1 FOR ALL "Q1"
                   C2 FOR ALL "Q2"
                   C3 FOR ALL "DTL"
           END-IF
           IF C3 > 0
               IF C1 > 0 AND C2 = 0
                   DISPLAY "Q1 DTL"
               ELSE
                   IF C2 > 0 AND C1 = 0
                       DISPLAY "Q2 DTL"
                   ELSE
                       DISPLAY "?? DTL"
                   END-IF
               END-IF
           END-IF.
