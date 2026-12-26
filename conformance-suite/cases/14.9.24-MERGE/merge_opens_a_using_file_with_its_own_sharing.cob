      *>--- conformance-case
      *> id: merge_opens_a_using_file_with_its_own_sharing
      *> rules: [GR-14.9.24.4-7, 2014-GR-14.9.23.3-7,
      *>    2002-GR-14.8.23.3-7, 2014-GR-14.9.26.3-2,
      *>    2002-GR-14.8.26.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-34, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR7 a) (§2014:14.9.23.3 GR7, §2002:14.8.23.3
      *> GR7): a SHARING clause with the ALL phrase makes the implicit
      *> OPEN one with SHARING WITH READ ONLY; "otherwise, the
      *> initiation is performed as if an OPEN statement with the INPUT
      *> phrase and without a SHARING phrase is executed". IN1 has
      *> SHARING WITH NO OTHER, so its own clause decides the sharing
      *> mode. OTHER-1 has the same physical file open in the input
      *> mode and shares it with all other. The table of the OPEN
      *> statement for shared files (§2023:14.9.27.4 GR4, Table 19)
      *> refuses a request to share with no other there: I-O status 61.
      *> The USE procedure displays it and stops the run unit.
      *> A compiler that opens every USING file SHARING WITH READ ONLY
      *> is not refused (a normal open in the table), and displays
      *> OUTPUT PROCEDURE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGOWNSH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgownsh1.dat"
               SHARING WITH NO OTHER
               FILE STATUS IS S1.
           SELECT OTHER-1 ASSIGN TO "mrgownsh1.dat"
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS S2.
           SELECT IN2 ASSIGN TO "mrgownsh2.dat".
           SELECT SW ASSIGN TO "mrgownsh.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-R PIC X(3).
       FD  OTHER-1.
       01  OTHER-1-R PIC X(3).
       FD  IN2.
       01  IN2-R PIC X(3).
       SD  SW.
       01  SW-R PIC X(3).
       WORKING-STORAGE SECTION.
       01  S1 PIC X(2).
       01  S2 PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN1.
       U-P.
           DISPLAY "USE " S1
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT OTHER-1
           MOVE "AAA" TO OTHER-1-R
           WRITE OTHER-1-R
           CLOSE OTHER-1
           OPEN OUTPUT IN2
           MOVE "BBB" TO IN2-R
           WRITE IN2-R
           CLOSE IN2
           OPEN INPUT OTHER-1
           DISPLAY "OTHER " S2
           MERGE SW ON ASCENDING KEY SW-R
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-S
           DISPLAY "AFTER THE MERGE"
           STOP RUN.
       OUT-S SECTION.
       OUT-P.
           DISPLAY "OUTPUT PROCEDURE".
