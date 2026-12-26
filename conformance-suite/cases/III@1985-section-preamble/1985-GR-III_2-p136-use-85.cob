      *>--- conformance-case
      *> id: 1985-GR-III_2-p136-use-85
      *> rules: [1985-GR-III.2-p136, 1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR3: "The file remains in the open mode"
      *> The open mode lasts until a CLOSE without REEL or UNIT: after
      *> CLOSE REEL the file is still in the input mode, so a CLOSE
      *> without the phrase succeeds (00, not the 42 of a file not in
      *> an open mode); after that CLOSE the READ ends 47. The CLOSE
      *> REEL shows only its status class, 0: it is 07 on a
      *> non-reel/unit medium and 00 on a reel/unit one (§1985:VII.1.3.5,
      *> "the referenced file is on a non-reel/unit medium"), and which
      *> medium the ASSIGN literal names is the implementor's
      *> (§1985:VII.2.3.4 GR3). No READ follows the CLOSE REEL: on a
      *> reel/unit medium "the file position indicator is set to
      *> indicate that no next reel/unit exists" (§1985:VII.4.2.4 GR3,
      *> F), on a non-reel/unit one it is unchanged, so what that READ
      *> returns depends on the medium.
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
           DISPLAY "CLOSE-REEL " FS(1:1).
           CLOSE F.
           DISPLAY "CLOSE " FS.
           READ F AT END DISPLAY "EOF3".
           DISPLAY "UNREACHED".
           STOP RUN.
