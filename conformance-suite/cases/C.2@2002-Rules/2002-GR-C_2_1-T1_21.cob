      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_21
      *> rules: [2002-GR-C.2.1-T1.21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 21 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KATA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 データ PIC 9(3) VALUE 12.
       01 カウント PIC 9(3) VALUE 30.
       PROCEDURE DIVISION.
           ADD データ TO カウント.
           DISPLAY カウント.
           IF カウント = 42
               DISPLAY "KATAKANA NAMES OK"
           ELSE
               DISPLAY "KATAKANA NAMES WRONG"
           END-IF.
           STOP RUN.
