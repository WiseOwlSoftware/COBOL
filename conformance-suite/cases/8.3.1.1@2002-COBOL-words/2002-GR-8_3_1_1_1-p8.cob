      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p8
      *> rules: [2002-GR-8.3.1.1.1-p8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p8 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           DISPLAY "MAIN START"
           CALL "XYZPROG"
           DISPLAY "MAIN END"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG AS "XYZPROG".
       PROCEDURE DIVISION.
           DISPLAY "IN XYZPROG"
           GOBACK.
       END PROGRAM SUBPROG.
