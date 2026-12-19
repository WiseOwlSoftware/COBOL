      *>--- conformance-case
      *> id: 2002-SR-9_1_17-p2
      *> rules: [2002-SR-9.1.17-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.17 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Merge files may
      *> be referenced only by RETURN and MERGE; but the MERGE on
      *> alphanumeric key MKEY reads the native collating sequence,
      *> which the program never fixes to STANDARD-1; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MFILE ASSIGN TO "MRGWK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC         PIC X(2).
       FD  IN2.
       01  IN2-REC         PIC X(2).
       SD  MFILE.
       01  MREC.
           05 MKEY         PIC X.
           05 MVAL         PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-FLAG        PIC X VALUE "N".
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
           MERGE MFILE ON ASCENDING KEY MKEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-SEC
           DISPLAY "END"
           STOP RUN.
       OUT-SEC SECTION.
       OUT-PARA.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN MFILE
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       DISPLAY MREC
               END-RETURN
           END-PERFORM.
