      *>--- conformance-case
      *> id: GR-14_9_24_4-13
      *> rules: [GR-14.9.24.4-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.4 GR13 c): a record shorter than the fixed length of
      *> file-name-4 "is filled with alphanumeric space characters" when that
      *> file has no national record alone. Arm a), a national record, is
      *> sort_merge_national_fill_2023; arm b) needs the SELECT WHEN clause,
      *> an optional element (§2023:A.4.8).
      *> Fails if characters 6 to 10 of a record are anything but spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGPAD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUTF ASSIGN TO "MRGOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MWORK ASSIGN TO "MRGWRK.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1 RECORD CONTAINS 5 CHARACTERS.
       01  IN1-REC PIC X(5).
       FD  IN2 RECORD CONTAINS 5 CHARACTERS.
       01  IN2-REC PIC X(5).
       FD  OUTF RECORD CONTAINS 10 CHARACTERS.
       01  OUT-REC PIC X(10).
       SD  MWORK RECORD CONTAINS 5 CHARACTERS.
       01  M-REC.
           05 M-KEY PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "AAAAA" TO IN1-REC
           WRITE IN1-REC
           MOVE "CCCCC" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "BBBBB" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE MWORK ON ASCENDING KEY M-KEY
               USING IN1 IN2
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTF
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF OUT-REC (6:5) = SPACES
                           DISPLAY OUT-REC (1:5) " PAD=SPACES"
                       ELSE
                           DISPLAY OUT-REC (1:5) " PAD=OTHER"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
