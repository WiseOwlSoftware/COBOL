      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-13
      *> rules: [2002-SR-14.8.23.2-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR13 (MERGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR5:
      *> collating sequence is 'b) Second, ... the program collating
      *> sequences'; the alphanumeric key SW-KEY is ordered by the
      *> native sequence, since no STANDARD-1 alphabet is named; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGREL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K2.
           SELECT OUTF ASSIGN TO "MRGOUT.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       FD  OUTF.
       01  OUT-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  K2 PIC 9(4).
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "AAAA" TO IN1-REC
           WRITE IN1-REC
           MOVE "CCCC" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE 1 TO K2
           MOVE "BBBB" TO IN2-REC
           WRITE IN2-REC
           MOVE 2 TO K2
           MOVE "DDDD" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL EOF-FLAG = "Y"
               READ OUTF
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
