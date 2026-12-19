      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2-p3
      *> rules: [2002-GR-8.3.1.1.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2 p3 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> Within an implementation, a given system-name shall not belong
      *> to more than one of the following types of system-names:
      *> device-name, feature-name, and switch-name; what the text
      *> leaves to the implementor, which this test does not show: The
      *> rule binds only names 'within an implementation'. Which
      *> device-, feature- and switch-names exist is the implementor's
      *> choice (8.3.1.1.2 p1). A portable program names none, so it can
      *> show no effect. Also, DISPLAY WS-N shows an unedited numeric
      *> item; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNAME1.
      * Device-, feature- and switch-names are the implementor's;
      * a portable program names none, so it shows only acceptance.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE 'HELLO'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           DISPLAY 'DONE'
           STOP RUN.
