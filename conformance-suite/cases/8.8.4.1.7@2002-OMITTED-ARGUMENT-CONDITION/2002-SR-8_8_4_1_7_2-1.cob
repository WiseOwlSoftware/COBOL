      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_7_2-1
      *> rules: [2002-SR-8.8.4.1.7.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.7.2 SR1 (Omitted-argument condition). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 14.8.4.1: OMITTED is only in CALL Format 3, which
      *> takes AS program-prototype-name-1 or AS NESTED; Format 1 USING
      *> admits only identifier-2, so CALL ... USING OMITTED is invalid;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBPROG" AS NESTED USING OMITTED
           CALL "SUBPROG" AS NESTED USING WS-ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ARG PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL LK-ARG.
           IF LK-ARG IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "PRESENT " LK-ARG
           END-IF
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
