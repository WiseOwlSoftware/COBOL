      *>--- conformance-case
      *> id: 2002-GR-14_8_7_3-4
      *> rules: [2002-GR-14.8.7.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.7.3 GR4 (COMPUTE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMPGR4.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC 9.
000600 01 A PIC 99.
000700 01 B PIC 99.
       01  X-E PIC X.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
000800 PROCEDURE DIVISION.
000900     COMPUTE X ROUNDED = 7 / 2
           MOVE X TO X-E
001000     DISPLAY "X=" X-E
001100     COMPUTE X = 5 * 4
001200         ON SIZE ERROR DISPLAY "SIZE ERROR"
001300         NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
001400     END-COMPUTE
           MOVE X TO X-E
001500     DISPLAY "X=" X-E
001600     COMPUTE A B = 2 + 3 * 4
           MOVE A TO A-E
           MOVE B TO B-E
001700     DISPLAY "A=" A-E " B=" B-E
001800     STOP RUN.
