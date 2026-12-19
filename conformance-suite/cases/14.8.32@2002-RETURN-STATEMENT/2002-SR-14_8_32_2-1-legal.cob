      *>--- conformance-case
      *> id: 2002-SR-14_8_32_2-1-legal
      *> rules: [2002-SR-14.8.32.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.2 SR1 (RETURN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR1
      *> is witnessed by INTO a distinct WS item, but SORT on
      *> alphanumeric SORT-KEY X(3) with no STANDARD-1 PROGRAM COLLATING
      *> SEQUENCE reads the native collating sequence; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(3).
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "300" TO SORT-REC
           RELEASE SORT-REC
           MOVE "100" TO SORT-REC
           RELEASE SORT-REC
           MOVE "200" TO SORT-REC
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE INTO WS-REC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY WS-REC
               END-RETURN
           END-PERFORM.
