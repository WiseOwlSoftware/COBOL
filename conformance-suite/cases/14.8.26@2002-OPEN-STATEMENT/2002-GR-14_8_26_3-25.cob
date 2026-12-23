      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-25
      *> rules: [2002-GR-14.8.26.3-25, 2014-GR-14.9.26.3-25]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR25 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENFAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MISSING-FILE ASSIGN TO "NOSUCHF1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  MISSING-FILE.
       01  MISSING-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STATUS PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       FILE-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON MISSING-FILE.
       FILE-ERR-PARA.
           DISPLAY "USE STATUS " WS-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN INPUT MISSING-FILE
           DISPLAY "OPENED " WS-STATUS
           STOP RUN.
