      *>--- conformance-case
      *> id: 2002-GR-D_2_2-p1-2
      *> rules: [2002-GR-D.2.2-p1, 2014-GR-B.3.1-T1.2, 2014-GR-C.3-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D.2.2 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> inventory-2002 w4 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGFOLD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XΣY PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY xςy
           STOP RUN.
