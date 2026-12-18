      *>--- conformance-case
      *> id: 2002-GR-13_16_12_3-1
      *> rules: [2002-GR-13.16.12.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.3 GR1 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> When a report file (lines spaced by LINE PLUS, no PAGE clause)
      *> is reread through a separate sequential FD, must each READ
      *> return exactly one printed line? Or are the records, including
      *> spacing, implementor-defined? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "CODEOUT".
           SELECT IN-FILE ASSIGN TO "CODEOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 7 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 7 CHARACTERS.
       01  IN-REC.
           05 IN-CODE PIC XX.
           05 IN-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5).
       01  WS-EOF  PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DTL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) SOURCE WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "HELLO" TO WS-NAME
           GENERATE DTL
           MOVE "WORLD" TO WS-NAME
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY IN-CODE "|" IN-DATA
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
