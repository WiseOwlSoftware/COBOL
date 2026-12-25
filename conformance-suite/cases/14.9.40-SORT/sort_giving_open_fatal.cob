      *>--- conformance-case
      *> id: sort_giving_open_fatal
      *> rules: [GR-14.9.40.4-15]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if a SORT goes on after a fatal condition at the implicit
      *> OPEN of its GIVING file, or if the USE procedure of the file is
      *> not executed.
      *> §2023:14.9.40.4 GR15: "If a fatal exception condition exists for
      *> file-name-3 as a result of the implicit OPEN during file
      *> initiation, the SORT is terminated", and the USE procedures of
      *> the file are executed. The directory of L does not exist, so its
      *> OPEN has a permanent error: the first character of the status is
      *> 3, and the second one is not shown. The procedure is executed
      *> once, for the OPEN alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGIVNDIR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "sgivndir.tmp".
           SELECT L ASSIGN TO "sgivndir-no-such-dir/l.dat"
               FILE STATUS IS SL.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9.
          05 FILLER PIC X(3).
       FD L.
       01 LR PIC X(4).
       WORKING-STORAGE SECTION.
       01 SL PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UL SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON L.
       UL-P.
           DISPLAY "USE L " SL (1:1)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           SORT SW ON ASCENDING KEY SK
               INPUT PROCEDURE IS FEED
               GIVING L
           DISPLAY "AFTER THE SORT"
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "2NEW" TO SR
           RELEASE SR
           MOVE "1NEW" TO SR
           RELEASE SR.
