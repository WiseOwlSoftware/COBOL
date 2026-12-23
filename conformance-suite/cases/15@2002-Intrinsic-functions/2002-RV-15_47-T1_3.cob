      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_3
      *> rules: [2002-RV-15.47-T1.3, 2014-RV-15.55-T1.3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABC".
          05 E PIC X OCCURS 3 TIMES INDEXED BY IX.
       01 D1 USAGE INDEX.
       01 D2 USAGE INDEX.
       PROCEDURE DIVISION.
           SET IX TO 1
           SET D1 TO IX
           SET IX TO 3
           SET D2 TO IX
           SET IX TO FUNCTION MAX(D1 D2)
           DISPLAY E(IX)
           SET IX TO 2
           SET D1 TO IX
           SET IX TO 1
           SET D2 TO IX
           SET IX TO FUNCTION MAX(D1 D2)
           DISPLAY E(IX)
           STOP RUN.
