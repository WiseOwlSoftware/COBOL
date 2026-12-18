      *>--- conformance-case
      *> id: 2002-GR-14_1_3-3
      *> rules: [2002-GR-14.1.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR3 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ONE".
       01 WS-B PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY REFERENCE WS-A OMITTED
           MOVE "TWO" TO WS-A
           CALL "SUBPROG" USING BY REFERENCE WS-A WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(3).
       01 LB PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE LA OPTIONAL LB.
           DISPLAY "A=" LA
           IF LB IS OMITTED
               DISPLAY "B OMITTED"
           ELSE
               DISPLAY "B=" LB
           END-IF
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
