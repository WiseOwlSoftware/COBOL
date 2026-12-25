      *>--- conformance-case
      *> id: merge_continues_after_an_exception_of_a_giving_file
      *> rules: [2002-GR-14.8.23.3-12, 2014-GR-14.9.23.3-12,
      *>    GR-14.9.24.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR12. OTHER-1 has the physical file of OUT1
      *> open, so the implicit OPEN of OUT1 in the output mode has the
      *> I-O status 61 (§2023:9.1.13.9 rule 1 e), which is not fatal. By
      *> GR12 a, when the USE procedure completes normally, "the file
      *> connector that caused the exception condition is processed as
      *> if the exception did not exist". The first record is then
      *> written "as if a WRITE statement" had been executed, and the
      *> file is not open: status 48. The USE procedure displays each
      *> status and stops the run unit at 48. A MERGE that bypasses the
      *> file, or that ends after the OPEN, shows no 48.
      *> The checking of EC-I-O is on, so that each of these I-O
      *> status values is an exception condition (§2023:14.6.13.1.1).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGCONT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgcont1.dat".
           SELECT IN2 ASSIGN TO "mrgcont2.dat".
           SELECT OUT1 ASSIGN TO "mrgcont3.dat" FILE STATUS IS S1.
           SELECT OTHER-1 ASSIGN TO "mrgcont3.dat".
           SELECT SW ASSIGN TO "mrgcont.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-R PIC X(3).
       FD  IN2.
       01  IN2-R PIC X(3).
       FD  OUT1.
       01  OUT1-R PIC X(3).
       FD  OTHER-1.
       01  OTHER-1-R PIC X(3).
       SD  SW.
       01  SW-R PIC X(3).
       WORKING-STORAGE SECTION.
       01  S1 PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUT1.
       U-P.
           DISPLAY "USE " S1
           IF S1 = "48"
               STOP RUN
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN1 IN2 OTHER-1
           MOVE "AAA" TO IN1-R
           WRITE IN1-R
           MOVE "CCC" TO IN1-R
           WRITE IN1-R
           MOVE "BBB" TO IN2-R
           WRITE IN2-R
           MOVE "OLD" TO OTHER-1-R
           WRITE OTHER-1-R
           CLOSE IN1 IN2 OTHER-1
           OPEN INPUT OTHER-1
           MERGE SW ON ASCENDING KEY SW-R
               USING IN1 IN2 GIVING OUT1
           DISPLAY "AFTER THE MERGE"
           STOP RUN.
