      *>--- conformance-case
      *> id: 1985-GR-III_2-p136-use-85
      *> rules: [1985-GR-III.2-p136]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR3: "The file remains in the open mode"
      *> The open mode lasts until a CLOSE without REEL or UNIT:
      *> CLOSE REEL on a non-reel file is 07 and leaves it open for
      *> READ; after CLOSE the READ ends 47.
      *> Sibling of the withdrawn 1985-GR-III_2-p136 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P136U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p136u.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-P SECTION.
       MAIN-P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R. WRITE R.
           MOVE "BBBB" TO R. WRITE R.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF1".
           DISPLAY "READ1 " FS " " R.
           CLOSE F REEL.
           DISPLAY "CLOSE-REEL " FS.
           READ F AT END DISPLAY "EOF2".
           DISPLAY "READ2 " FS " " R.
           CLOSE F.
           READ F AT END DISPLAY "EOF3".
           DISPLAY "UNREACHED".
           STOP RUN.
