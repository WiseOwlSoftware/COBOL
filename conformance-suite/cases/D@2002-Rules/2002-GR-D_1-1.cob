      *>--- conformance-case
      *> id: 2002-GR-D_1-1
      *> rules: [2002-GR-D.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D.1 GR1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> the review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: Suite portability rule:
      *> never DISPLAY an unedited numeric item. QRST-UVW is PIC 99, and
      *> its displayed form belongs to the implementor (14.9.11.4 GR1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LETTERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AbcXyz          PIC X(5) VALUE "HELLO".
       01  Qrst-Uvw        PIC 99 VALUE 3.
       01  Edt-Out         PIC 99.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 4 TO qrst-uvw
           DISPLAY abcxyz
           DISPLAY ABCXYZ (1:4)
           MOVE QRST-UVW TO edt-out
           DISPLAY EDT-OUT
           STOP RUN.
