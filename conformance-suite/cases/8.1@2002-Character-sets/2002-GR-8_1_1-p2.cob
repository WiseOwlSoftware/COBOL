      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p2
      *> rules: [2002-GR-8.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p2 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Must a 2002 compiler accept characters outside the COBOL
      *> character repertoire such as @ # % { } ~ in alphanumeric
      *> literals, or may the implementor exclude them, and must DISPLAY
      *> reproduce them when the compile and run character sets differ?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(12) VALUE "Mixed@#%case".
       PROCEDURE DIVISION.
           DISPLAY WS-TEXT
           IF WS-TEXT = "Mixed@#%case"
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           DISPLAY "a{b}c~d"
           STOP RUN.
