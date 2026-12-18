      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_5
      *> rules: [2002-GR-C.2.1-T1.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 5 (?). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEBTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-א PIC X(4) VALUE "ALEF".
       01 X-ב PIC X(3) VALUE "BET".
       01 X-שלום PIC X(6) VALUE "SHALOM".
       PROCEDURE DIVISION.
           DISPLAY X-א
           DISPLAY X-ב
           DISPLAY X-שלום
           STOP RUN.
