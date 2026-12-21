      *>--- conformance-case
      *> id: GR-9_3_5_3-4
      *> rules: [GR-9.3.5.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.5.3 GR4 (Polymorphism). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSIGN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-AMT1     PIC 9(4)V99 VALUE 1234.50.
       01  WS-AMT2     PIC 9(5)V99 VALUE 12.30.
       01  WS-ED1      PIC #9,999.99.
       01  WS-ED2      PIC ###,##9.99.
       PROCEDURE DIVISION.
           MOVE WS-AMT1 TO WS-ED1
           MOVE WS-AMT2 TO WS-ED2
           DISPLAY "[" WS-ED1 "]"
           DISPLAY "[" WS-ED2 "]"
           STOP RUN.
