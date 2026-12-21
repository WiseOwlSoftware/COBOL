      *>--- conformance-case
      *> id: SR-13_18_58_3-3
      *> rules: [SR-13.18.58.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.58.3 SR3 (TYPEDEF clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.58.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MONEY-T TYPEDEF IS EXTERNAL PIC 9(4)V99.
       01 AMT TYPE MONEY-T.
       01 AMT-ED PIC 9(4).99.
       PROCEDURE DIVISION.
           MOVE 12.5 TO AMT
           MOVE AMT TO AMT-ED
           DISPLAY AMT-ED
           ADD 1 TO AMT
           MOVE AMT TO AMT-ED
           DISPLAY AMT-ED
           STOP RUN.
