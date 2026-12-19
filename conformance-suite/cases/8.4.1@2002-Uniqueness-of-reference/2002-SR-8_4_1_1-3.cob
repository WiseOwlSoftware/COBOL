      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-3
      *> rules: [2002-SR-8.4.1.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 SR3 (Uniqueness of reference). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 8.4.1.1 SR3: a name 'is unique within the context
      *> of a VARYING clause', so SOURCE K in the VARYING entry names
      *> the counter (1,2,3), not W-GRP's K (7); what the text leaves to
      *> the implementor, which this test does not show: The program
      *> reads back a report file to show the line. Its record layout
      *> and how it encodes the AFTER/BEFORE ADVANCING line positioning
      *> (a leading blank record, control characters, record length) are
      *> device and implementor choices (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-21); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYWIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYRPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 W-GRP.
          05 K PIC 9 VALUE 7.
       REPORT SECTION.
       RD R1.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 OCCURS 3 STEP 2
                VARYING K FROM 1 BY 1 SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE RPT-FILE
           DISPLAY "GENERATED"
           STOP RUN.
