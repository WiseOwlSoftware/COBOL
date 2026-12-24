      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-5
      *> rules: [2002-FMT-7.2.15.1, 2014-FMT-7.3.16.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.15.1 and §2014:7.3.16.1: LISTING { ON | OFF }, ON an
      *> optional word. All three forms are written.
      *> Fails if a form of the directive is refused, or if the item
      *> after LISTING OFF is left out of the program.
       >>LISTING
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSTTST2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ALPHA".
       >>LISTING OFF
       01 WS-B PIC X(4) VALUE "BETA".
       >>LISTING ON
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
