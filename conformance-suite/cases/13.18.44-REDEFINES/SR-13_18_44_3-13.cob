      *>--- conformance-case
      *> id: SR-13_18_44_3-13
      *> rules: [SR-13.18.44.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR13 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.44.3 SR13) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 K1 PIC X(3) VALUE "ABC".
       01 A PIC X(4) VALUE "1234".
       01 B REDEFINES A PIC 9(4).
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           DISPLAY K1.
           MOVE B TO B-E
           DISPLAY B-E.
           ADD 1 TO B.
           DISPLAY A.
           STOP RUN.
