      *>--- conformance-case
      *> id: SR-13_18_57_3-3
      *> rules: [SR-13.18.57.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR3 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.57.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSTRONG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT TYPEDEF STRONG.
          05 PX PIC X(3).
          05 PY PIC 9(2).
       01 S TYPE PT.
       01 REC.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       66 R RENAMES A THRU B.
       01  PY-E1 PIC Z9.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO PX OF S
           MOVE 42 TO PY OF S
           DISPLAY R
           DISPLAY PX OF S
           MOVE PY OF S TO PY-E1
           DISPLAY PY-E1
           STOP RUN.
