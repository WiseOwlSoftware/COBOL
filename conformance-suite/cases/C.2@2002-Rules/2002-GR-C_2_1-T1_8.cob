      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_8
      *> rules: [2002-GR-C.2.1-T1.8, 2014-GR-B.3.1-T1.15]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 8 (?). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BENGALI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-অক PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY WS-অক.
           STOP RUN.
