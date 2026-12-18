      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-p2
      *> rules: [2002-GR-8.5.2.6-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.6 p2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL VALUE "ABCDE".
           05  T-EL PIC X OCCURS 5 TIMES INDEXED BY I.
       01  SAVE-IX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET I TO 4
           SET SAVE-IX TO I
           SET I TO 2
           DISPLAY T-EL (I)
           SET I TO SAVE-IX
           DISPLAY T-EL (I)
           STOP RUN.
