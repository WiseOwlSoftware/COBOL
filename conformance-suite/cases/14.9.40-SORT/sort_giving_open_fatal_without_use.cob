      *>--- conformance-case
      *> id: sort_giving_open_fatal_without_use
      *> rules: [GR-14.9.40.4-15, 2014-GR-14.9.36.3-15,
      *>    2002-GR-14.8.36.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR15 (§2014:14.9.36.3 GR15, §2002:14.8.36.3
      *> GR14): "If a fatal exception condition exists for file-name-3
      *> as a result of the implicit OPEN during file initiation, the
      *> SORT is terminated."
      *> The directory of L does not exist, so its OPEN has a permanent
      *> error, status 3x, to which no USE procedure applies: it is not
      *> General rule 17 that ends the SORT. Whether the implementor
      *> then ends the run unit or goes on after the SORT statement
      *> (§2023:9.1.13.1), nothing more is displayed: STOP RUN follows.
      *> Fails if the SORT goes on after the OPEN: its WRITE to a file
      *> that is not open is a logic error, and the procedure shows it.
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGIVFAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "sgivfatw.tmp".
           SELECT L ASSIGN TO "sgivfat-no-such-dir/l.dat"
               FILE STATUS IS S1.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC 9.
       FD L.
       01 LR PIC 9.
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-L SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
       D-L-P.
           DISPLAY "LOGIC ERROR"
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "SORT"
           SORT SW ON ASCENDING KEY SR
               INPUT PROCEDURE IS FEED
               GIVING L
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE 2 TO SR
           RELEASE SR
           MOVE 1 TO SR
           RELEASE SR.
