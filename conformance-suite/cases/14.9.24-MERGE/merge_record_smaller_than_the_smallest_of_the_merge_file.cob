      *>--- conformance-case
      *> id: merge_record_smaller_than_the_smallest_of_the_merge_file
      *> rules: [GR-14.9.24.4-7]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR7 b: "If file-name-1 is specified with
      *> variable-length records and the size of the record read" from a
      *> USING file "is smaller than the smallest record allowed in the
      *> file description entry for file-name-1, the
      *> EC-SORT-MERGE-RELEASE exception condition is set to exist and
      *> the execution of the MERGE statement is terminated."
      *> The USING files are line sequential and describe records of 8,
      *> within the 4 to 8 of SW (§2023:14.9.24.3 SR3). A WRITE does not
      *> transfer the spaces to the right of the rightmost nonspace
      *> character (§2023:14.9.51.4 GR21), and "the length of each record
      *> is determined by the number of characters between the preceding
      *> line delimiter and the following line delimiter"
      *> (§2023:9.1.7.2): AAAAAA is a record of 6, AB one of 2. The first
      *> MERGE has only records of 6 and sets no condition.
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgls1.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN2 ASSIGN TO "mrgls2.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT OUT1 ASSIGN TO "mrgls3.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT SW ASSIGN TO "mrgls.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-R PIC X(8).
       FD  IN2.
       01  IN2-R PIC X(8).
       FD  OUT1.
       01  OUT1-R PIC X(8).
       SD  SW RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  SW-4 PIC X(4).
       01  SW-8.
           05  SW-K PIC X(4).
           05  FILLER PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE.
       U-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN1 IN2
           MOVE "BBBBBB" TO IN2-R
           WRITE IN2-R
           MOVE "AAAAAA" TO IN1-R
           WRITE IN1-R
           CLOSE IN1 IN2
           MERGE SW ON ASCENDING KEY SW-K
               USING IN1 IN2 GIVING OUT1
           DISPLAY "LONG ENOUGH"
           OPEN OUTPUT IN1
           MOVE "AB" TO IN1-R
           WRITE IN1-R
           CLOSE IN1
           MERGE SW ON ASCENDING KEY SW-K
               USING IN1 IN2 GIVING OUT1
           DISPLAY "END"
           STOP RUN.
