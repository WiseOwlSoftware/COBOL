      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-5
      *> rules: [2002-GR-9.1.12.6-5]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-11]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.6 GR5 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> I-O status = 45 ... no record description entry was selected
      *> for processing with the FORMAT clause or the CODE-SET clause;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3: 'The CODE-SET clause is dependent upon a device
      *> capable of supporting the specified code.' Whether a CODE-SET
      *> file can be written and read at all, with status 00 rather than
      *> a failure, is left to the processor. No portable program can
      *> force status 45 (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-11); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS45.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "IOS45DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  TF
           CODE-SET IS A1.
       01  TF-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CODE-SET ACCEPTED"
           STOP RUN.
