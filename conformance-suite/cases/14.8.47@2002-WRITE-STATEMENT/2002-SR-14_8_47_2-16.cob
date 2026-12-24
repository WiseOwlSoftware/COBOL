      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-16
      *> rules: [2002-SR-14.8.47.2-16]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR16 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR16: When mnemonic-name-1 is specified, the name
      *> is associated with a feature-name specified by the implementor.
      *> Mnemonic-name-1 is defined in the SPECIAL-NAMES paragraph; what
      *> the text leaves to the implementor, which this test does not
      *> show: "the name is associated with a feature-name specified by
      *> the implementor": the implementor decides which feature-names
      *> exist (C01 is not standard) and what advancing each causes. No
      *> mnemonic-name-1 can be written portably (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.1-183); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTMNEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "WRTMNEM.OUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "HEADING LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           DISPLAY "WRITE1 " WS-STAT
           MOVE "DETAIL LINE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
           DISPLAY "WRITE2 " WS-STAT
           CLOSE PRT-FILE
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.
