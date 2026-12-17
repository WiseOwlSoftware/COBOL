      *>--- conformance-case
      *> id: 2002-GR-13_16_50_3-7
      *> rules: [2002-GR-13.16.50.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.50.3 GR7 (SIGN clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER VALUE -123.
       01 B PIC S9(3) SIGN IS TRAILING VALUE +5.
       01 C PIC S9(4).
       01 D PIC -9(4).
       PROCEDURE DIVISION.
           ADD A B GIVING C.
           MOVE C TO D.
           DISPLAY D.
           IF A < B
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF.
           STOP RUN.
