      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-1
      *> rules: [2002-GR-14.8.1.3-1]
      *> accept: [2002]
      *> stdin: 2002-GR-14_8_1_3-1.txt
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR1 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: the transfer from the hardware device
      *> replaces the content of identifier-1 only, so SENTINEL stays
      *> ZZZZZ. The test's DISPLAY of PIC 99 LEN-OUT breaks portability;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR1: 'Any conversion of data required between the
      *> hardware device and the data item ... is defined by the
      *> implementor'; GR5 and GR2 leave the default device and the
      *> transfer size to the implementor, so IN-ITEM's new content is
      *> open (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 IN-ITEM  PIC X(5) VALUE "AAAAA".
          05 SENTINEL PIC X(5) VALUE "ZZZZZ".
       PROCEDURE DIVISION.
           ACCEPT IN-ITEM
           DISPLAY "SENTINEL=" SENTINEL
           DISPLAY "DONE"
           STOP RUN.
