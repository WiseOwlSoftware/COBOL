      *>--- conformance-case
      *> id: GR-14_9_22_4-14
      *> rules: [GR-14.9.22.4-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.22.4 GR14 (INSPECT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.22.4 GR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(10) VALUE "ABXABYABZZ".
       01 WS-FROM PIC XX    VALUE "ZZ".
       PROCEDURE DIVISION.
           INSPECT WS-A REPLACING ALL "AB" BY ZEROS.
           DISPLAY WS-A.
           INSPECT WS-A REPLACING ALL WS-FROM BY SPACES.
           DISPLAY "[" WS-A "]".
           STOP RUN.
