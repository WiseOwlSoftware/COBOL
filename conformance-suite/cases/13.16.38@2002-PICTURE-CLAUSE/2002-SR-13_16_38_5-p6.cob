      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p6
      *> rules: [2002-SR-13.16.38.5-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 p6 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: E3 PIC 999 is an unedited numeric item and the
      *> program DISPLAYs it; its device form is the implementor's.
      *> Making E3 numeric-edited (ZZ9) keeps the P-position check; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 99V99 VALUE 1.5.
       01 E1 PIC ZZ.ZZ.
       01 B  PIC VPP9 VALUE .007.
       01 E2 PIC 9.999.
       01 C  PIC 9PP VALUE 300.
       01 E3 PIC ZZ9.
       01 D  PIC S99V99 VALUE -1.25.
       01 E4 PIC ---.--.
       PROCEDURE DIVISION.
           MOVE A TO E1
           DISPLAY "[" E1 "]"
           MOVE B TO E2
           DISPLAY "[" E2 "]"
           MOVE C TO E3
           DISPLAY "[" E3 "]"
           MOVE D TO E4
           DISPLAY "[" E4 "]"
           STOP RUN.
