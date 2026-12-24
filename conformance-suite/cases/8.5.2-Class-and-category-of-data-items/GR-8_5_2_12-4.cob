      *>--- conformance-case
      *> id: GR-8_5_2_12-4
      *> rules: [GR-8.5.2.12-4]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.12 GR4 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the API drafts (checked against the 2023
      *> text, §2023:8.5.2.12 GR4) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINCLS.OUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-NUM PIC 99 VALUE 40.
       01  W-PROD PIC 99.
       01  W-NUM-E PIC Z9.
       01  W-PROD-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           ADD LINAGE-COUNTER TO W-NUM
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           COMPUTE W-PROD = LINAGE-COUNTER * 7
           MOVE W-PROD TO W-PROD-E
           DISPLAY W-PROD-E
           CLOSE PRT-FILE
           STOP RUN.
