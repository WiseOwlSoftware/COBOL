      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-3
      *> rules: [2002-GR-14.8.1.3-3]
      *> accept: [2002]
      *> stdin: 2002-GR-14_8_1_3-3.txt
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR3 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR3: "If a hardware device is capable of
      *> transferring data of the same size as the receiving data item,
      *> the transferred data is stored in the receiving data item.";
      *> what the text leaves to the implementor, which this test does
      *> not show: GR5 "The implementor shall specify the device that is
      *> used if the FROM option is not specified"; GR2 "The implementor
      *> shall define, for each hardware device, the size of a data
      *> transfer"; GR1 conversion "defined by the implementor"; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCGR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM      PIC X(1) VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT WS-ITEM
           DISPLAY "ACCEPT DONE"
           STOP RUN.
