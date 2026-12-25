      *>--- conformance-case
      *> id: sort_giving_locked_file_terminates
      *> rules: [2002-GR-14.8.36.3-14, 2014-GR-14.9.36.3-15]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if a SORT goes on after a fatal condition at the implicit
      *> OPEN of its GIVING file, or if the USE procedure of the file is
      *> not executed.
      *> §2002:14.8.36.3 GR14 (§2014:14.9.36.3 GR15): "If a fatal
      *> exception condition exists for file-name-3 as a result of the
      *> implicit OPEN during file initiation, the SORT is terminated",
      *> and the USE procedures of the file are executed.
      *> L was closed WITH LOCK, so its OPEN has the status 38, a
      *> permanent error. The procedure is executed once, for the OPEN
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGIVLCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "sgivlckw.tmp".
           SELECT L ASSIGN TO "sgivlckl.dat" FILE STATUS IS SL.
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
           DISPLAY "USE L " SL
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT L
           CLOSE L WITH LOCK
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
