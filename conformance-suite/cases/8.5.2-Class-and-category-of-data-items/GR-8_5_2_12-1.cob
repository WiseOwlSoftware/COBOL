      *>--- conformance-case
      *> id: GR-8_5_2_12-1
      *> rules: [GR-8.5.2.12-1, GR-8.5.2.1-p1, GR-8.5.2.1-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.12 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the WEAK drafts (checked against the 2023
      *> text, §2023:8.5.2.12) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N        PIC S9(3)V9 VALUE -12.5.
       01  U        PIC 9(3)    VALUE 7.
       01  B        PIC 9(3)    BLANK WHEN ZERO.
       01  E        PIC -999.9.
       01  U-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD U TO N
           MOVE N TO E
           DISPLAY "[" E "]"
           ADD 5 TO U
           MOVE U TO U-E
           DISPLAY "[" U-E "]"
           IF U IS NUMERIC
               DISPLAY "U NUMERIC"
           END-IF
           COMPUTE B = U - 12
           DISPLAY "[" B "]"
           STOP RUN.
