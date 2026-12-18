      *>--- conformance-case
      *> id: 2002-GR-C_1-p1
      *> rules: [2002-GR-C.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.1 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Letters-Az PIC X(5) VALUE "ABCDE".
       01 letters-az PIC 9(3) VALUE 123.
       01 Mixed-Word-Q PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY Mixed-Word-Q
           DISPLAY Letters-Az
           STOP RUN.
