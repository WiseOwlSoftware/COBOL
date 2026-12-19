      *>--- conformance-case
      *> id: 2002-GR-14_8_12_3-2
      *> rules: [2002-GR-14.8.12.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.12.3 GR2 (EVALUATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           PERFORM CHK
           MOVE 1 TO X
           PERFORM CHK
           MOVE 5 TO X
           PERFORM CHK
           MOVE 6 TO X
           PERFORM CHK
           STOP RUN.
       CHK.
           EVALUATE X
             WHEN 1 THRU 5
               MOVE X TO X-E
               DISPLAY "IN " X-E
             WHEN OTHER
               MOVE X TO X-E
               DISPLAY "OUT " X-E
           END-EVALUATE.
