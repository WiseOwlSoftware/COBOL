      *>--- conformance-case
      *> id: FMT-13_18_52_2
      *> rules: [FMT-13.18.52.2, 2014-FMT-13.18.52.1, FMT-13.16.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.2 (SIGN clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNSEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER
              VALUE -12.
       01 X1 REDEFINES N1 PIC X(4).
       01 N2 PIC S9(3) SIGN TRAILING SEPARATE VALUE +5.
       01 X2 REDEFINES N2 PIC X(4).
       01 N3 PIC S9(3) SIGN IS TRAILING SEPARATE CHARACTER.
       01 X3 REDEFINES N3 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY X1
           DISPLAY X2
           MOVE -7 TO N3
           DISPLAY X3
           STOP RUN.
