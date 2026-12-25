      *>--- conformance-case
      *> id: pb140_close_status-use-85
      *> rules: [1985-GR-VII.4.2.4-1, 1985-GR-VII.4.2.4-5,
      *>    1985-GR-VII.4.2.4-7, 1985-GR-III.2-p136]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR1: "A CLOSE statement may only be executed
      *> for a file in an open mode"
      *> §1985:VII.4.2.4 GR7: "the file is removed from the open
      *> mode"
      *> §1985:VII.4.2.4 GR5: "no end-of-file or reel/unit processing
      *> is performed for the file"
      *> §1985:VII.1.3.5: "A CLOSE statement is attempted for a file
      *> not in the open mode"
      *> A CLOSE without REEL or UNIT removes the file from the open
      *> mode (it may be opened again), CLOSE UNIT leaves it open (a
      *> CLOSE follows it successfully), CLOSE of an optional absent
      *> file is successful, and a CLOSE of a file that is not open
      *> ends 42. CLOSE UNIT shows only its status class, 0: it is 07
      *> on a non-reel/unit medium and 00 on a reel/unit one
      *> (§1985:VII.1.3.5, "the referenced file is on a non-reel/unit
      *> medium"), and which medium the ASSIGN literal names is the
      *> implementor's (§1985:VII.2.3.4 GR3).
      *> Sibling of the withdrawn pb140_close_status (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140CSU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb140csu.dat"
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL G ASSIGN TO "pb140csug.dat"
               FILE STATUS IS WS-GT.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       FD G.
       01 G-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-GT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       D1-P.
           DISPLAY "USE " WS-ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           OPEN OUTPUT S
           DISPLAY "OPENS=" WS-ST
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S
           DISPLAY "CLOSE1=" WS-ST
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           CLOSE S UNIT
           DISPLAY "UNIT CLASS " WS-ST (1:1)
           CLOSE S
           DISPLAY "CLOSE3=" WS-ST
           OPEN INPUT G
           DISPLAY "OPTG=" WS-GT
           CLOSE G UNIT
           DISPLAY "GUNIT CLASS " WS-GT (1:1)
           CLOSE G
           DISPLAY "GCLOSE CLASS " WS-GT (1:1)
           CLOSE S
           DISPLAY "UNREACHED"
           STOP RUN.
