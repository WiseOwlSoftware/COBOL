      *>--- conformance-case
      *> id: pb6888-redefines-record-size-85
      *> rules: [1985-GR-VI.5.10.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.4 GR1: "Storage allocation starts at
      *> data-name-2"
      *> §1985:VII.1.3.5: "The input-output statement is successfully
      *> executed and no further information is available"
      *> A redefinition starts at the storage of the item it
      *> redefines and adds none: the three record descriptions of F
      *> each occupy four positions, so the three records written
      *> through F are read back through a four-position record of G
      *> as 12AB, 56CD and EFGH, and then the end of the file.
      *> Sibling of the withdrawn
      *> pb3256_fd_record_size_redefiners_add_nothing_85 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6888RD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "PB6888RD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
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
       FD  G.
       01  GR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  GS PIC XX.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F.
           MOVE "12AB" TO RA.
           WRITE RA.
           MOVE 56 TO RG-1.
           MOVE "CD" TO RG-2.
           WRITE RG.
           MOVE "EFGH" TO CA.
           WRITE RC.
           CLOSE F.
           DISPLAY "WRITTEN " FS.
           OPEN INPUT G.
           READ G AT END DISPLAY "EOF-1".
           DISPLAY "R1 " GS " " GR.
           READ G AT END DISPLAY "EOF-2".
           DISPLAY "R2 " GS " " GR.
           READ G AT END DISPLAY "EOF-3".
           DISPLAY "R3 " GS " " GR.
           READ G AT END DISPLAY "AT END " GS.
           CLOSE G.
           STOP RUN.
