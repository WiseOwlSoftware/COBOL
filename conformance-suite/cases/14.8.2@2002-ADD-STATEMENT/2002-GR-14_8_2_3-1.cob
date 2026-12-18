      *>--- conformance-case
      *> id: 2002-GR-14_8_2_3-1
      *> rules: [2002-GR-14.8.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.3 GR1 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 1.
       01 B PIC 99 VALUE 2.
       01 C PIC 99 VALUE 10.
       01 D PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD A B TO A C
           DISPLAY A
           DISPLAY C
           ADD 5 TO D
           DISPLAY D
           STOP RUN.
