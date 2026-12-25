      *>--- conformance-case
      *> id: merge_bypasses_a_giving_file_that_is_not_opened
      *> rules: [2014-GR-14.9.23.3-12]
      *> accept: [2014]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> The USE procedure returns after a critical I-O status, and
      *> §2014:9.1.12 leaves to the implementor what the run unit does
      *> then; hence not portable.
      *> §2014:14.9.23.3 GR12: "all the merged records are written on
      *> each file referenced by file-name-4". GR12 a: "If a fatal
      *> exception condition exists as a result of this implicit OPEN
      *> statement and there is an applicable USE procedure that
      *> completes normally, processing for the file connector that
      *> caused the exception condition is bypassed." OUT1 was closed
      *> WITH LOCK, so its implicit OPEN has the I-O status 38
      *> (§2014:9.1.12.5), which is fatal. Its USE procedure is executed
      *> once, no WRITE or CLOSE follows, and OUT2 receives the three
      *> records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGBYP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgbyp1.dat".
           SELECT IN2 ASSIGN TO "mrgbyp2.dat".
           SELECT OUT1 ASSIGN TO "mrgbyp3.dat" FILE STATUS IS S1.
           SELECT OUT2 ASSIGN TO "mrgbyp4.dat".
           SELECT SW ASSIGN TO "mrgbyp.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-R PIC X(3).
       FD  IN2.
       01  IN2-R PIC X(3).
       FD  OUT1.
       01  OUT1-R PIC X(3).
       FD  OUT2.
       01  OUT2-R PIC X(3).
       SD  SW.
       01  SW-R PIC X(3).
       WORKING-STORAGE SECTION.
       01  S1 PIC X(2).
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUT1.
       U-P.
           DISPLAY "USE " S1.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN1 IN2 OUT1
           MOVE "AAA" TO IN1-R
           WRITE IN1-R
           MOVE "CCC" TO IN1-R
           WRITE IN1-R
           MOVE "BBB" TO IN2-R
           WRITE IN2-R
           CLOSE IN1 IN2
           CLOSE OUT1 WITH LOCK
           MERGE SW ON ASCENDING KEY SW-R
               USING IN1 IN2 GIVING OUT1 OUT2
           DISPLAY "AFTER THE MERGE"
           OPEN INPUT OUT2
           PERFORM UNTIL EOF-SW = "Y"
               READ OUT2
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY OUT2-R
               END-READ
           END-PERFORM
           CLOSE OUT2
           STOP RUN.
