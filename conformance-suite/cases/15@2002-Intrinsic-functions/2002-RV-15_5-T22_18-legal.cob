      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_18-legal
      *> rules: [2002-RV-15.5-T22.18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 18 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCFILE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-INFO   PIC X(40).
       01 WS-C      PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION EXCEPTION-FILE TO WS-INFO
           MOVE FUNCTION EXCEPTION-FILE (1:1) TO WS-C
           IF WS-C = WS-INFO (1:1)
               DISPLAY "ANUM REFMOD OK"
           ELSE
               DISPLAY "ANUM REFMOD BAD"
           END-IF
           STOP RUN.
