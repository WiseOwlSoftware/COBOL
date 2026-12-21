      *>--- conformance-case
      *> id: GR-14_7_6-3
      *> rules: [GR-14.7.6-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.7.6 GR3 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:14.7.6
      *> GR3) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 X PIC 9(3) VALUE 10.
          05 Y PIC X(3) VALUE "ABC".
          05 Z PIC 9(3) VALUE 5.
       01 G2.
          05 X PIC 9(3) VALUE 100.
          05 Y PIC 9(3) VALUE 200.
          05 Z PIC X(3) VALUE "QQQ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD CORRESPONDING G1 TO G2.
           DISPLAY X OF G2.
           DISPLAY Y OF G2.
           DISPLAY Z OF G2.
           SUBTRACT CORRESPONDING G1 FROM G2.
           DISPLAY X OF G2.
           DISPLAY Y OF G2.
           STOP RUN.
