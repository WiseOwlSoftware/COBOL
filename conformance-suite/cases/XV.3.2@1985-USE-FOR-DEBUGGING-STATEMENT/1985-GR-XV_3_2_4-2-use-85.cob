      *>--- conformance-case
      *> id: 1985-GR-XV_3_2_4-2-use-85
      *> rules: [1985-GR-XV.3.2.4-2, 1985-GR-XV.2.1.3-2,
      *>    1985-GR-XV.1.3.4-p2]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-35, use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.4 GR2: "After the execution of any OPEN or
      *> CLOSE statement that references file-name-1"
      *> §1985:XV.3.2.4 GR2: "After the execution of any READ
      *> statement (after any other specified USE procedure) not
      *> resulting in the execution of an associated AT END or
      *> INVALID KEY imperative statement"
      *> The debugging section of a file runs after each OPEN and
      *> CLOSE, after a READ that does not take its AT END or INVALID
      *> KEY phrase (after the USE procedure of the file), and after
      *> DELETE and START; the READ that takes AT END runs none. The
      *> READ that ends the file with no AT END phrase is 10 here, so
      *> no critical status arises.
      *> The section runs after the statement, not before it: "??" is
      *> moved to the FILE STATUS item before each such statement, and
      *> the section shows the first character of the I-O status that
      *> the statement gave it (0, 1 for the end of the file, 2 for no
      *> such record). A section that runs before OPEN, CLOSE, READ,
      *> START or DELETE shows a question mark.
      *> Sibling of the withdrawn 1985-GR-XV_3_2_4-2
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
      *> OFILE stands in no USE FOR DEBUGGING statement: its OPEN and
      *> CLOSE run no debugging section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGFILEU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE"
               FILE STATUS IS T-STAT.
           SELECT RFILE ASSIGN TO "RFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS R-KEY
               FILE STATUS IS T-STAT.
           SELECT OFILE ASSIGN TO "OFILE"
               FILE STATUS IS T-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       FD  RFILE.
       01  RREC PIC X(10).
       FD  OFILE.
       01  OREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  T-STAT PIC XX.
       01  R-KEY  PIC 9(4).
       01  INV    PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SEC SECTION.
           USE FOR DEBUGGING ON TFILE RFILE.
       DBG-PAR.
           DISPLAY "    DEBUG " DEBUG-NAME (1:5) " " T-STAT (1:1).
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
       ERR-PAR.
           DISPLAY "    ERROR PROCEDURE " T-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           DISPLAY "OPEN OUTPUT".
           MOVE "??" TO T-STAT.
           OPEN OUTPUT TFILE.
           DISPLAY "WRITE".
           MOVE "RECORD1" TO TREC.
           WRITE TREC.
           DISPLAY "CLOSE".
           MOVE "??" TO T-STAT.
           CLOSE TFILE.
           DISPLAY "OPEN INPUT".
           MOVE "??" TO T-STAT.
           OPEN INPUT TFILE.
           DISPLAY "READ A RECORD".
           MOVE "??" TO T-STAT.
           READ TFILE AT END DISPLAY "    AT END".
           DISPLAY "READ AT END".
           MOVE "??" TO T-STAT.
           READ TFILE AT END DISPLAY "    AT END".
           DISPLAY "CLOSE".
           MOVE "??" TO T-STAT.
           CLOSE TFILE.
           DISPLAY "OPEN INPUT".
           MOVE "??" TO T-STAT.
           OPEN INPUT TFILE.
           DISPLAY "READ A RECORD".
           MOVE "??" TO T-STAT.
           READ TFILE AT END DISPLAY "    AT END".
           DISPLAY "READ AT END, NO AT END PHRASE".
           MOVE "??" TO T-STAT.
           READ TFILE.
           DISPLAY "CLOSE".
           MOVE "??" TO T-STAT.
           CLOSE TFILE.
       P2.
           DISPLAY "RELATIVE: OPEN OUTPUT, WRITE, CLOSE, OPEN I-O".
           MOVE "??" TO T-STAT.
           OPEN OUTPUT RFILE.
           MOVE 1 TO R-KEY.
           MOVE "RELATIVE1" TO RREC.
           WRITE RREC INVALID KEY MOVE "Y" TO INV.
           MOVE "??" TO T-STAT.
           CLOSE RFILE.
           MOVE "??" TO T-STAT.
           OPEN I-O RFILE.
           DISPLAY "START".
           MOVE "??" TO T-STAT.
           START RFILE KEY IS EQUAL TO R-KEY
               INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "START, NO SUCH RECORD".
           MOVE 5 TO R-KEY.
           MOVE "??" TO T-STAT.
           START RFILE KEY IS EQUAL TO R-KEY
               INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "READ, NO SUCH RECORD".
           MOVE "??" TO T-STAT.
           READ RFILE INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "REWRITE".
           MOVE 1 TO R-KEY.
           REWRITE RREC INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "DELETE".
           MOVE "??" TO T-STAT.
           DELETE RFILE INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "DELETE, NO SUCH RECORD".
           MOVE "??" TO T-STAT.
           DELETE RFILE INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "CLOSE".
           MOVE "??" TO T-STAT.
           CLOSE RFILE.
           DISPLAY "A FILE NOT NAMED: OPEN OUTPUT, CLOSE".
           OPEN OUTPUT OFILE.
           CLOSE OFILE.
           DISPLAY "END".
           STOP RUN.
       SHOW-INV.
           IF INV = "Y"
               DISPLAY "    INVALID KEY"
           ELSE
               DISPLAY "    NO INVALID KEY".
           MOVE "N" TO INV.
