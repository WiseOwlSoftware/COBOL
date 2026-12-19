      *>--- conformance-case
      *> id: 2002-GR-14_8_23_3-10
      *> rules: [2002-GR-14.8.23.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.3 GR10 (MERGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR3a: ASCENDING merges 'from the lowest value… according to the
      *> rules for comparison' — a nonnumeric key read in the native
      *> sequence; WS-CNT is an unedited numeric item DISPLAYed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGOUT2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUTF ASSIGN TO "MRGOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MW ASSIGN TO "MRGWK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(2).
       FD IN2.
       01 IN2-REC PIC X(2).
       FD OUTF.
       01 OUT-REC PIC X(2).
       SD MW.
       01 MW-REC.
          05 MW-KEY PIC X.
          05 MW-TAG PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-CNT PIC 9 VALUE 0.
       01 WS-CNT-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A1" TO IN1-REC
           WRITE IN1-REC
           MOVE "C1" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B2" TO IN2-REC
           WRITE IN2-REC
           MOVE "D2" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE MW ON ASCENDING KEY MW-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-SEC
           MOVE "N" TO WS-EOF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
           STOP RUN.
       OUT-SEC SECTION.
       OUT-PARA.
           OPEN OUTPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               RETURN MW
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       WRITE OUT-REC FROM MW-REC
               END-RETURN
           END-PERFORM
           CLOSE OUTF.
