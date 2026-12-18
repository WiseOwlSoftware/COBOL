      *>--- conformance-case
      *> id: 2002-GR-8_5_2_4-3
      *> rules: [2002-GR-8.5.2.4-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.4 GR3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE BIT.
           05  A1 PIC 1(4) USAGE BIT.
           05  B1 PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"1010" TO A1
           MOVE B"0011" TO B1
           IF G = B"10100011"
               DISPLAY "GROUP COMPARES AS BOOLEAN"
           ELSE
               DISPLAY "GROUP NOT EQUAL"
           END-IF
           MOVE B"11110000" TO G
           IF A1 = B"1111" AND B1 = B"0000"
               DISPLAY "BOOLEAN MOVE TO GROUP OK"
           ELSE
               DISPLAY "BOOLEAN MOVE TO GROUP WRONG"
           END-IF
           STOP RUN.
