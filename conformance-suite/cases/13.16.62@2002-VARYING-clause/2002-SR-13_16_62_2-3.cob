      *>--- conformance-case
      *> id: 2002-SR-13_16_62_2-3
      *> rules: [SR-13.18.64.3-3, 2002-SR-13.16.62.2-3,
      *>    2014-SR-13.18.64.2-1, 2014-SR-13.18.64.2-3,
      *>    2002-SR-13.16.62.2-1, SR-13.18.64.3-1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.62.2 SR3 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR1:
      *> in a report group description entry the VARYING entry needs "a
      *> multiple LINE or multiple COLUMN clause"; the test gives OCCURS
      *> 3 TIMES there and no multiple COLUMN clause; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.64.3 SR3 keeps the rule. Fails if data-name-1 is
      *> refused, or not taken, in its own BY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYRPT".
           SELECT IN-FILE ASSIGN TO "VARYRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 80 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 80 CHARACTERS.
       01  IN-REC PIC X(80).
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "*".
           05  COLUMNS 3 5 7 PIC 9
               VARYING R-I FROM 1 BY R-I
               SOURCE R-I.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "NO DATA"
               NOT AT END DISPLAY IN-REC(1:7)
           END-READ
           CLOSE IN-FILE
           STOP RUN.
