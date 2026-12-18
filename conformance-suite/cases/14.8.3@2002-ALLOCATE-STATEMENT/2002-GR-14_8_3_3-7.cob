      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-7
      *> rules: [2002-GR-14.8.3.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.3 GR7 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCINI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC BASED.
          05 A        PIC X(3) VALUE "ABC".
          05 FILLER   PIC X(2) VALUE "ZZ".
          05 N        PIC 9(3) VALUE 42.
          05 B        PIC X(2).
          05 M        PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE REC INITIALIZED.
           DISPLAY "[" REC "]".
           DISPLAY "[" A "]".
           DISPLAY "[" N "]".
           DISPLAY "[" B "]".
           DISPLAY "[" M "]".
           STOP RUN.
