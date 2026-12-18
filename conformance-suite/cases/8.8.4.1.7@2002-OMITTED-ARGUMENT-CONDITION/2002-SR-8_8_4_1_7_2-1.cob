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
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING OMITTED
           CALL "SUBPROG" USING WS-ARG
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
