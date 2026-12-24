      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-6
      *> rules: [2002-SR-14.8.23.2-6, 2014-SR-14.9.23.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.2 SR6 (MERGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "Alphabet-name-2 shall reference an alphabet that defines a
      *> national collating sequence" (§2014:14.9.23.2 SR6, the same
      *> words). NAT-SEQ is one, and orders C before B before A, so
      *> the merged records come out in that order: a compiler that
      *> refuses the alphabet or merges by the native sequence fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "IN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "IN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUTF ASSIGN TO "OUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MW ASSIGN TO "MW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC.
           05 IN1-K PIC N(1).
           05 IN1-T PIC X(1).
       FD  IN2.
       01  IN2-REC.
           05 IN2-K PIC N(1).
           05 IN2-T PIC X(1).
       FD  OUTF.
       01  OUT-REC.
           05 OUT-K PIC N(1).
           05 OUT-T PIC X(1).
       SD  MW.
       01  MW-REC.
           05 MW-K PIC N(1).
           05 MW-T PIC X(1).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE N"C" TO IN1-K
           MOVE "1" TO IN1-T
           WRITE IN1-REC
           MOVE N"A" TO IN1-K
           MOVE "3" TO IN1-T
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE N"B" TO IN2-K
           MOVE "2" TO IN2-T
           WRITE IN2-REC
           CLOSE IN2
           MERGE MW ON ASCENDING KEY MW-K
               COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ
               USING IN1 IN2
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL EOF-FLAG = "Y"
               READ OUTF
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       DISPLAY "REC " OUT-T
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
