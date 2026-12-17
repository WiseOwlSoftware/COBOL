      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-6
      *> rules: [2002-GR-7.1.2.3-6]
      *> accept: [2002]
      *> files: [DISP.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR6 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           IF X = 1
               COPY DISP.
           ELSE
               DISPLAY "N"
           END-IF
           DISPLAY "C".
           STOP RUN.
