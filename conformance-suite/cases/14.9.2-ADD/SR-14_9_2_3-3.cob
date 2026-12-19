      *>--- conformance-case
      *> id: SR-14_9_2_3-3
      *> rules: [SR-14.9.2.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.2.3 SR3 (ADD statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3) VALUE 10.
       01 Z PIC 9.9 VALUE 0.
       01  X-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 2 3 TO X.
           MOVE X TO X-E
           DISPLAY X-E.
           ADD 1.5 2.5 GIVING Z.
           DISPLAY Z.
           ADD -1 TO X.
           MOVE X TO X-E
           DISPLAY X-E.
           STOP RUN.
