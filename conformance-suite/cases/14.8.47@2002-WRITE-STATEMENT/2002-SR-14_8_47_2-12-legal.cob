      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-12-legal
      *> rules: [2002-SR-14.8.47.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR12 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Sorting on the nonnumeric key SRT-REC under the native
      *> collating sequence: whether ALPHA precedes BETA is the native
      *> sequence's choice. Fix: STANDARD-1 as PROGRAM COLLATING
      *> SEQUENCE; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRT12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT-FILE ASSIGN TO "WRT12SRT".
           SELECT OUT-FILE ASSIGN TO "WRT12DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT-FILE.
       01  SRT-REC PIC X(10).
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "READ [" OUT-REC "]"
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           DISPLAY "DONE"
           STOP RUN.
       IN-PROC.
           MOVE "BETA" TO SRT-REC
           RELEASE SRT-REC
           MOVE "ALPHA" TO SRT-REC
           RELEASE SRT-REC.
       OUT-PROC.
           OPEN OUTPUT OUT-FILE
           PERFORM 2 TIMES
               RETURN SRT-FILE
                   AT END CONTINUE
                   NOT AT END
                       MOVE SRT-REC TO OUT-REC
                       WRITE OUT-REC
               END-RETURN
           END-PERFORM
           CLOSE OUT-FILE.
