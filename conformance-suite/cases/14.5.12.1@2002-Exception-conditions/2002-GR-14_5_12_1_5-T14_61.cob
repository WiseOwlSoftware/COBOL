      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_61
      *> rules: [2002-GR-14.5.12.1.5-T14.61]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 61 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP" USING OMITTED
           DISPLAY "NOT REACHED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC X(3).
       LINKAGE SECTION.
       01 LK-A PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL LK-A.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
           MOVE LK-A TO WS-B
           DISPLAY "NO EXCEPTION"
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
