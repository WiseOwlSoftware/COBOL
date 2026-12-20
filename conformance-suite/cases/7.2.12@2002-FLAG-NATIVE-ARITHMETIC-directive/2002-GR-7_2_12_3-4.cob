      *>--- conformance-case
      *> id: 2002-GR-7_2_12_3-4
      *> rules: [2002-GR-7.2.12.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.12.3 GR4 (FLAG-NATIVE-ARITHMETIC directive). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>FLAG-NATIVE-ARITHMETIC ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAGNAT.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X = 7 * 6
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
