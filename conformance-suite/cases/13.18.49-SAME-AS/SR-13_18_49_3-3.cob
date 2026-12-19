      *>--- conformance-case
      *> id: SR-13_18_49_3-3
      *> rules: [SR-13.18.49.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.3 SR3 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ORIG.
          05 A PIC X(3) VALUE "ABC".
          05 B PIC 9(2) VALUE 42.
       01 COPYG SAME AS ORIG.
       01  B-E1 PIC Z9.
       01  B-E2 PIC Z9.
       01  FN-LENGTH-E1 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO A OF COPYG
           MOVE 7 TO B OF COPYG
           DISPLAY A OF COPYG
           MOVE B OF COPYG TO B-E1
           DISPLAY B-E1
           DISPLAY A OF ORIG
           MOVE B OF ORIG TO B-E2
           DISPLAY B-E2
           MOVE FUNCTION LENGTH (COPYG) TO FN-LENGTH-E1
           DISPLAY FN-LENGTH-E1
           STOP RUN.
