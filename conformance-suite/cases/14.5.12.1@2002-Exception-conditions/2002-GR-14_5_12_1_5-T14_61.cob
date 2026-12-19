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
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: OMITTED exists only in the program-prototype CALL
      *> (Format 3), here CALL "SUBP" AS NESTED, whose literal names a
      *> directly contained program (§2002:14.8.4.2 SR13, SR21).
      *> EC-PROGRAM-ARG-OMITTED is Fatal; with checking on, the
      *> applicable USE declarative is executed (14.5.12.1.2 GR2);
      *> corrected by hand after scripts/spec/place_witnesses.py.
       >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DUMMY PIC X VALUE SPACE.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING OMITTED
           DISPLAY "NOT REACHED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC X(3) VALUE SPACES.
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
