      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_16-p1
      *> rules: [2002-GR-8.3.1.1.1.16-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.16 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNEMTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS MY-OUTPUT-DEVICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MNEMONIC USED" UPON MY-OUTPUT-DEVICE
           ADD 1 TO WS-COUNT
           DISPLAY "COUNT " WS-COUNT UPON MY-OUTPUT-DEVICE
           STOP RUN.
