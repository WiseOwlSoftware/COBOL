      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_57
      *> rules: [2002-GR-14.5.12.1.5-T14.57]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 57 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STROVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SHORT PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO WS-SHORT
           STRING "ABCDEF" DELIMITED BY SIZE
               INTO WS-SHORT
           END-STRING
           DISPLAY "[" WS-SHORT "]"
           DISPLAY "CONTINUED"
           STOP RUN.
