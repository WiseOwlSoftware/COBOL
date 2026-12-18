      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_1
      *> rules: [2002-GR-C.2.1-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 1 (?). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. latin1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 zähler PIC 9(3) VALUE 7.
       01 Ärger PIC X(5) VALUE "latin".
       PROCEDURE DIVISION.
           ADD 5 TO zähler
           DISPLAY zähler
           DISPLAY Ärger
           STOP RUN.
