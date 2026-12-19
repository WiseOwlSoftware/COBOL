      *>--- conformance-case
      *> id: SR-13_18_45_3-6
      *> rules: [SR-13.18.45.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.45.3 SR6 (RENAMES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.45.3 SR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CREC CONSTANT RECORD.
           05 Q PIC X(3) VALUE "QQQ".
       01 REC.
           05 A PIC X(3) VALUE "ABC".
           05 B PIC X(3) VALUE "DEF".
           05 C PIC X(3) VALUE "GHI".
       66 R RENAMES A THRU B.
       66 S RENAMES B.
       PROCEDURE DIVISION.
           DISPLAY CREC
           DISPLAY R
           DISPLAY S
           MOVE "XYZUVW" TO R
           DISPLAY REC
           STOP RUN.
