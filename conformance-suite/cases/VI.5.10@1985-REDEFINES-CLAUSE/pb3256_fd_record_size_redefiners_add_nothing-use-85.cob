      *>--- conformance-case
      *> id: pb3256_fd_record_size_redefiners_add_nothing-use-85
      *> rules: [1985-GR-VI.5.10.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the length of the record being processed
      *> does not conform to the fixed file attributes"
      *> REDEFINES adds nothing to the record size: the records of F
      *> are four characters however many redefinitions follow, so a
      *> six-character record is read as 12AB and then 56.
      *> Sibling of the withdrawn
      *> pb3256_fd_record_size_redefiners_add_nothing_85 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3256U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "PB3256B.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F ASSIGN TO "PB3256B.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  GR PIC X(6).
       FD  F.
       01  RA PIC X(4).
       01  RG.
           05 RG-1 PIC 99.
           05 RG-1X REDEFINES RG-1 PIC XX.
           05 RG-2 PIC XX.
       01  RC.
           05 CA PIC X(4).
           05 CR REDEFINES CA PIC X(4).
           05 CB REDEFINES CA.
              10 CB-1 PIC X(2).
              10 CB-2 PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-1.
           DISPLAY "DECL " FS.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT G.
           MOVE "12AB56" TO GR.
           WRITE GR.
           CLOSE G.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF-1 " FS.
           DISPLAY "R1 " FS " " RA.
           READ F AT END DISPLAY "EOF-2 " FS.
           DISPLAY "R2 " FS " " RA(1:2).
           READ F AT END DISPLAY "AT END " FS.
           CLOSE F.
           STOP RUN.
