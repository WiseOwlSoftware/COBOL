      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p9
      *> rules: [2002-GR-8.3.1.1.1-p9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p9 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> For an externalized user-defined word without an AS phrase
      *> (e.g. a separately compiled PROGRAM-ID EXT-SUB), what name does
      *> the implementor externalize, and does CALL "EXT-SUB" match it?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTNAME-MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "START".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           CALL "EXTSUB"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTSUB.
       PROCEDURE DIVISION.
           DISPLAY "IN EXTSUB"
           EXIT PROGRAM.
       END PROGRAM EXTSUB.
       END PROGRAM EXTNAME-MAIN.
