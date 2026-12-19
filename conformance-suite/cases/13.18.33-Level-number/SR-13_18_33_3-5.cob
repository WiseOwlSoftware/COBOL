      *>--- conformance-case
      *> id: SR-13_18_33_3-5
      *> rules: [SR-13.18.33.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.33.3 SR5 (Level-number). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W-COUNT PIC 9(2) VALUE 7.
       01  W-REC.
           05  W-A PIC X(3) VALUE "ABC".
               88  A-IS-ABC VALUE "ABC".
           05  W-B.
               49  W-C PIC X(2) VALUE "DE".
       66  W-REN RENAMES W-A THRU W-B.
       01  W-COUNT-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE W-COUNT TO W-COUNT-E
           DISPLAY W-COUNT-E
           DISPLAY W-REN
           DISPLAY W-C
           IF A-IS-ABC
               DISPLAY "88 TRUE"
           ELSE
               DISPLAY "88 FALSE"
           END-IF
           STOP RUN.
