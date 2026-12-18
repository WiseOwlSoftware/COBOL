      *>--- conformance-case
      *> id: 2002-GR-14_1_3-12
      *> rules: [2002-GR-14.1.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR12 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 3.
       01 WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-N WS-FLAG
           DISPLAY "RESULT " WS-N
           DISPLAY "MAIN DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 9(2).
       01 LS-FLAG PIC X.
       PROCEDURE DIVISION USING LS-N LS-FLAG
           RAISING EC-USER-SUBERR.
           DISPLAY "SUB ENTERED"
           IF LS-FLAG = "Y"
               GOBACK RAISING EC-USER-SUBERR
           END-IF
           ADD 4 TO LS-N
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
