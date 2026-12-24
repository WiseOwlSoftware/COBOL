      *>--- conformance-case
      *> id: SR-13_18_53_3-7
      *> rules: [SR-13.18.53.3-7, 2014-FMT-13.18.53.1]
      *> accept: {from: 2014}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the expected line is read back from the report
      *> file through a second FD, and the report file's logical record
      *> structure is the implementor's (§2023:13.4.5.4 GR4).
      *> §2023:13.18.53.3 SR7 (SOURCE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCMULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SRCMULT.DAT".
           SELECT IN-FILE ASSIGN TO "SRCMULT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS R1.
       FD  IN-FILE
           RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 4.
       01  WS-B PIC 99 VALUE 5.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 OCCURS 2 STEP 3
              SOURCES ARE (WS-A + 1) (WS-B * 2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DL
           TERMINATE R1
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY IN-REC(1:5)
           END-READ
           CLOSE IN-FILE
           STOP RUN.
