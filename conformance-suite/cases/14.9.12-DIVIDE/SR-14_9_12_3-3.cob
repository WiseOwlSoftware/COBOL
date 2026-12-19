      *>--- conformance-case
      *> id: SR-14_9_12_3-3
      *> rules: [SR-14.9.12.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.12.3 SR3 (DIVIDE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       01 Y PIC 99.
       01 Q PIC 99.
       01 R PIC 99.
       PROCEDURE DIVISION.
           DIVIDE 4 INTO 100 GIVING X.
           DIVIDE 30 BY 5 GIVING Y.
           DIVIDE 17 BY 5 GIVING Q REMAINDER R.
           DISPLAY X.
           DISPLAY Y.
           DISPLAY Q.
           DISPLAY R.
           STOP RUN.
