      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_64-legal
      *> rules: [2002-RV-15.5-T22.64]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 64 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(3) VALUE "ABC".
       01 WS-B    PIC X(3) VALUE "ABC".
       01 WS-LO   PIC X(1) VALUE "A".
       01 WS-HI   PIC X(1) VALUE "B".
       01 WS-N    PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (FUNCTION STANDARD-COMPARE (WS-A WS-B))
             TO WS-N
           DISPLAY "LEN " WS-N
           IF FUNCTION STANDARD-COMPARE (WS-LO WS-HI) NOT =
              FUNCTION STANDARD-COMPARE (WS-HI WS-LO)
               DISPLAY "DIFF"
           ELSE
               DISPLAY "SAME"
           END-IF
           STOP RUN.
