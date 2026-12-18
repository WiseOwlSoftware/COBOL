      *>--- conformance-case
      *> id: 2002-GR-13_16_12_3-2
      *> rules: [2002-GR-13.16.12.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.3 GR2 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> When a report file written with vertical positioning (LINE PLUS
      *> 1) is reopened as a sequential input file, does each record
      *> read back hold exactly the code characters plus the line, with
      *> no line-control bytes or blank records? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "CODERPT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IFILE ASSIGN TO "CODERPT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           RECORD CONTAINS 12 CHARACTERS
           REPORT IS RPT.
       FD  IFILE
           RECORD CONTAINS 12 CHARACTERS.
       01  IREC PIC X(12).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
           05 COLUMN 6 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RFILE
           OPEN INPUT IFILE
           PERFORM UNTIL EOF-FLAG = "Y"
               READ IFILE
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       IF IREC(3:10) NOT = SPACES
                           DISPLAY IREC
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
