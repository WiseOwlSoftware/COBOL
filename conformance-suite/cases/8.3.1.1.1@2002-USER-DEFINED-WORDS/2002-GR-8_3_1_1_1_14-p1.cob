      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_14-p1
      *> rules: [2002-GR-8.3.1.1.1.14-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.14 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOCALE IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO MY-LOCALE
           DISPLAY "LOCALE DEFINED"
           DISPLAY WS-NUM
           STOP RUN.
