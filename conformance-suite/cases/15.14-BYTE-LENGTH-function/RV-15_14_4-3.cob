      *>--- conformance-case
      *> id: RV-15_14_4-3
      *> rules: [RV-15.14.4-3, 2014-RV-15.6-T22.7, 2014-FMT-15.13.1,
      *>    2014-RV-15.13.3-1, 2014-RV-15.13.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.14.4 RV3 (BYTE-LENGTH function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.14.4 RV3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYTELEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G2.
           05  A2      PIC X.
           05  B2      BINARY-LONG SYNCHRONIZED.
           05  C2      PIC X.
       01  X           PIC X(40).
       PROCEDURE DIVISION.
           INITIALIZE G2
           MOVE "Q" TO C2
           MOVE ALL "Z" TO X
           MOVE G2 TO X
           IF X(FUNCTION BYTE-LENGTH(G2) + 1:) = SPACES
              DISPLAY "OK"
           ELSE
              DISPLAY "SHORT"
           END-IF
           STOP RUN.
