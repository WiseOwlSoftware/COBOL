      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_26
      *> rules: [2002-SR-8.10-T1.26, 2014-SR-8.10-T1.35]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 26 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LCCOLL.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 LC_COLLATE PIC X(5) VALUE "HELLO".
000600 PROCEDURE DIVISION.
000700     SET LOCALE LC_COLLATE TO USER-DEFAULT
000800     DISPLAY LC_COLLATE
000900     STOP RUN.
