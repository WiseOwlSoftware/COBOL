      *>--- conformance-case
      *> id: 1985-GR-III_2-p205-use-85
      *> rules: [1985-GR-III.2-p205]
      *> accept: [85]
      *> requires: [A.3-28, A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> A WRITE continues an output file after CLOSE REEL; EXTEND
      *> appends; a WRITE after CLOSE ends 48. The CLOSE REEL shows
      *> only its status class, 0: it is 07 on a non-reel/unit medium
      *> and 00 on a reel/unit one (§1985:VII.1.3.5, "the referenced
      *> file is on a non-reel/unit medium"), and which medium the
      *> ASSIGN literal names is the implementor's (§1985:VII.2.3.4
      *> GR3).
      *> Sibling of the withdrawn 1985-GR-III_2-p205 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P205OUTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P205U.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RES PIC X(40) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       P-MAIN SECTION.
       P-MAIN-1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R.
           MOVE FS TO RES(1:2).
           CLOSE F REEL.
           MOVE FS(1:1) TO RES(4:1).
           MOVE "BBBB" TO R.
           WRITE R.
           MOVE FS TO RES(7:2).
           CLOSE F.
           MOVE FS TO RES(10:2).
           OPEN EXTEND F.
           MOVE "CCCC" TO R.
           WRITE R.
           MOVE FS TO RES(13:2).
           CLOSE F.
           MOVE FS TO RES(16:2).
           DISPLAY "P205 " RES.
           WRITE R.
           DISPLAY "UNREACHED".
           STOP RUN.
