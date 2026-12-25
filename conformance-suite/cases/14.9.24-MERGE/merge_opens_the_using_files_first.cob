      *>--- conformance-case
      *> id: merge_opens_the_using_files_first
      *> rules: [2014-GR-14.9.23.3-7, GR-14.9.24.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR7 a: each USING file is initiated "as if an
      *> OPEN statement with the INPUT phrase" had been executed, and
      *> "If an output procedure is specified, this initiation is
      *> performed before control passes to the output procedure."
      *> NOFILE is a file that is not present, so its implicit OPEN has
      *> the I-O status 35 (§2023:9.1.13.6). The USE procedure of the
      *> file is executed, displays the status and stops the run unit.
      *> The output procedure has not been reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGOPEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgopen1.dat" FILE STATUS IS S1.
           SELECT NOFILE ASSIGN TO "mrgopen-not-present.dat"
               FILE STATUS IS S2.
           SELECT SW ASSIGN TO "mrgopen.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-R PIC X(3).
       FD  NOFILE.
       01  NOFILE-R PIC X(3).
       SD  SW.
       01  SW-R PIC X(3).
       WORKING-STORAGE SECTION.
       01  S1 PIC X(2).
       01  S2 PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NOFILE.
       U-P.
           DISPLAY "USE " S2
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN1
           MOVE "AAA" TO IN1-R
           WRITE IN1-R
           CLOSE IN1
           MERGE SW ON ASCENDING KEY SW-R
               USING IN1 NOFILE
               OUTPUT PROCEDURE IS OUT-S
           DISPLAY "AFTER THE MERGE"
           STOP RUN.
       OUT-S SECTION.
       OUT-P.
           DISPLAY "OUTPUT PROCEDURE".
