      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-3
      *> rules: [2002-SR-8.4.1.2.2-3, 2014-SR-8.4.1.2.2-3,
      *>    2014-SR-8.4.1.2.2-2, 2002-SR-8.4.1.2.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.2.2 SR3 (Subscripts). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TROW OCCURS 3 TIMES.
             10 TCELL PIC X(2) OCCURS 4 TIMES.
       PROCEDURE DIVISION.
           MOVE "A1A2A3A4B1B2B3B4C1C2C3C4" TO TBL
           DISPLAY TCELL (2, 3)
           DISPLAY TCELL (3, 1)
           DISPLAY TROW (2)
           STOP RUN.
