      *>--- conformance-case
      *> id: merge_keeps_the_size_of_the_record_read
      *> rules: [2014-GR-14.9.23.3-7, GR-14.9.24.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR7 b: with variable-length records in
      *> file-name-1, the size of a record written to it "is the size of
      *> that record when it was read from file-name-2 or file-name-3,
      *> regardless of the content of the data item referenced by the
      *> DEPENDING ON phrase" of the RECORD clause of file-name-1. LW
      *> holds 5 before the MERGE. The records have 3, 6 and 4
      *> characters, and RETURN stores the size of each in LW
      *> (§2023:13.18.43.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSIZE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgsize1.dat".
           SELECT IN2 ASSIGN TO "mrgsize2.dat".
           SELECT SW ASSIGN TO "mrgsize.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
               DEPENDING ON L1.
       01  IN1-R PIC X(6).
       FD  IN2 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
               DEPENDING ON L2.
       01  IN2-R PIC X(6).
       SD  SW RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
               DEPENDING ON LW.
       01  SW-R.
           05 SW-K PIC X.
           05 SW-D PIC X(5).
       WORKING-STORAGE SECTION.
       01  L1 PIC 9.
       01  L2 PIC 9.
       01  LW PIC 9.
       01  LE PIC X.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN1 IN2
           MOVE 3 TO L1
           MOVE "AAA" TO IN1-R
           WRITE IN1-R
           MOVE 4 TO L1
           MOVE "CCCC" TO IN1-R
           WRITE IN1-R
           MOVE 6 TO L2
           MOVE "BBBBBB" TO IN2-R
           WRITE IN2-R
           CLOSE IN1 IN2
           MOVE 5 TO LW
           MERGE SW ON ASCENDING KEY SW-K
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-S
           STOP RUN.
       OUT-S SECTION.
       OUT-P.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SW
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       MOVE LW TO LE
                       DISPLAY LE " " SW-R (1:LW)
               END-RETURN
           END-PERFORM.
