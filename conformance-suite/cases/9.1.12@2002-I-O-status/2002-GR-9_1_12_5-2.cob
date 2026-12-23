      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-2
      *> rules: [2002-GR-9.1.12.5-2, 2014-FMT-12.4.4.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: ASSIGN TO literal-1 USING data-name-1 is a
      *> combination whose acceptance is the implementor's
      *> (§2002:12.3.4.2 SR6), and status 31 arises only from the
      *> implementor's USING rules (§2002:B.1 item 54); no rewrite
      *> witnesses the rule portably.
      *> §2002:9.1.12.5 GR2 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> Status 31: content of the USING data-name "is not consistent
      *> with the specification for the device-name or literal in the
      *> ASSIGN clause"; only an OPEN can show it; what the text leaves
      *> to the implementor, which this test does not show: What makes
      *> the USING data-name's content consistent with a device-name or
      *> literal is the implementor's choice. The meaning of device-name
      *> and literal, and the file found, are implementor-defined, so
      *> whether an OPEN gets 31, 00 or 35 is not portable (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-84); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS31P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "IOS31F" USING WS-NAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE.
       01  DATA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(8) VALUE "IOS31F".
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ASSIGN USING ACCEPTED"
           STOP RUN.
