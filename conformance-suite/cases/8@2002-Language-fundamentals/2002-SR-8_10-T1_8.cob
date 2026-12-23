      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_8
      *> rules: [2002-SR-8.10-T1.8, 2014-SR-8.10-T1.10]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 8 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BYTE-LENGTH       PIC X(5) VALUE "HELLO".
       01  SRC-ITEM          PIC X(7) VALUE "ABCDEFG".
       01  BL-CONST CONSTANT AS BYTE-LENGTH OF SRC-ITEM.
       01  OUT-NUM           PIC 9.
       PROCEDURE DIVISION.
           MOVE BL-CONST TO OUT-NUM
           DISPLAY BYTE-LENGTH
           DISPLAY OUT-NUM
           STOP RUN.
