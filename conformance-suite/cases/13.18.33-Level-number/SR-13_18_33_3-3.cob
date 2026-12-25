      *>--- conformance-case
      *> id: SR-13_18_33_3-3
      *> rules: [SR-13.18.33.3-3, GR-8.5.1.3.1-p1, SR-8.5.1.3.2-p2,
      *>    2014-SR-13.18.33.2-3, SR-8.3.2.2.13-p1, GR-8.5.1.3.1-p3,
      *>    2014-SR-8.3.1.1.1.13-p1, 2014-GR-8.5.1.2-p1,
      *>    2014-SR-8.5.1.2.1-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.33.3 SR3 (Level-number). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.33.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       1  REC-A.
           05 FLD-1 PIC X(3) VALUE "ABC".
           5  FLD-2 PIC X(3) VALUE "DEF".
       01 REC-B.
           2  GRP-1.
              03 SUB-1 PIC 9 VALUE 7.
           02 GRP-2.
              3  SUB-2 PIC 9 VALUE 8.
              03 SUB-3 PIC 9 VALUE 4.
       01 REC-C.
           9  SUB-4 PIC X VALUE "X".
           09 SUB-5 PIC X VALUE "Y".
       PROCEDURE DIVISION.
           DISPLAY REC-A
           DISPLAY REC-B
           DISPLAY GRP-2
           DISPLAY REC-C
           STOP RUN.
