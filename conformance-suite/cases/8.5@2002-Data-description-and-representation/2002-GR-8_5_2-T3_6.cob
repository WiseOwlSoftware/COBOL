      *>--- conformance-case
      *> id: 2002-GR-8_5_2-T3_6
      *> rules: [2002-GR-8.5.2-T3.6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 Table 3 row 6 (Data description and
      *> representation). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1   PIC 9(3) VALUE 5.
       01  N2   PIC 9 VALUE 5.
       01  N3   PIC 99V9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N1 = N2
               DISPLAY "N1 EQUALS N2"
           ELSE
               DISPLAY "N1 NOT EQUAL N2"
           END-IF
           IF N1 = N3
               DISPLAY "N1 EQUALS N3"
           ELSE
               DISPLAY "N1 NOT EQUAL N3"
           END-IF
           STOP RUN.
