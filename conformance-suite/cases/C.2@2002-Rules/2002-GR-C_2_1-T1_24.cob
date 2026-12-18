      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_24
      *> rules: [2002-GR-C.2.1-T1.24]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 24 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HANGUL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-가나   PIC X(3) VALUE "ABC".
       01  W-가다   PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           DISPLAY W-가나
           DISPLAY W-가다
           MOVE W-가나 TO W-가다
           DISPLAY W-가다
           STOP RUN.
