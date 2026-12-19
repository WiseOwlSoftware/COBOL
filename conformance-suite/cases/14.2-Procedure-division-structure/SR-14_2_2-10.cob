      *>--- conformance-case
      *> id: SR-14_2_2-10
      *> rules: [SR-14.2.2-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.2 SR10 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 5.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPROG" USING WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 9(3).
       PROCEDURE DIVISION USING LS-N.
       SUB-PARA.
           ADD 10 TO LS-N
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
