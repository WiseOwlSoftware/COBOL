      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-3
      *> rules: [2002-SR-13.16.55.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR3 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-PAIR TYPEDEF.
          05 PA PIC X(3).
          05 PB PIC 9(2).
       01 W TYPE T-PAIR.
       66 RR RENAMES PA OF W THRU PB OF W.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO PA OF W
           MOVE 12 TO PB OF W
           DISPLAY PA OF W
           DISPLAY RR
           STOP RUN.
