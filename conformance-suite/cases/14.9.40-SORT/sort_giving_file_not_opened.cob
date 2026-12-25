      *>--- conformance-case
      *> id: sort_giving_file_not_opened
      *> rules: [GR-14.9.40.4-15, 2014-GR-14.9.36.3-15,
      *>    2002-GR-14.8.36.3-14]
      *> accept: {from: 2002}
      *> requires: [A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if the SORT writes to a GIVING file that its implicit
      *> OPEN did not open, if the USE procedure of the file is not
      *> executed, or if the SORT ends at the status 61.
      *> §2023:14.9.40.4 GR15 (§2014:14.9.36.3 GR15, §2002:14.8.36.3
      *> GR14): the file is opened "as if an OPEN statement with the
      *> OUTPUT and SHARING WITH NO OTHER phrases had been executed",
      *> and "any associated USE AFTER EXCEPTION/ERROR procedures are
      *> executed".
      *> H holds the physical file of G open: status 61, a nonfatal
      *> condition, and the procedure completes normally, so that "the
      *> SORT statement continues": its implicit WRITE finds the file
      *> not open, status 48, and there the procedure ends with RESUME.
      *> The file still has the record KEPT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGIVNOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "sgivnopw.tmp".
           SELECT H ASSIGN TO "sgivnopg.dat"
               SHARING WITH NO OTHER.
           SELECT G ASSIGN TO "sgivnopg.dat" FILE STATUS IS SG.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9.
          05 FILLER PIC X(3).
       FD H.
       01 HR PIC X(4).
       FD G.
       01 GR PIC X(4).
       WORKING-STORAGE SECTION.
       01 SG PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UG SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       UG-P.
           IF SG = "61"
               DISPLAY "USE G 61"
           ELSE
               DISPLAY "USE G " SG
               RESUME AT NEXT STATEMENT
           END-IF.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT H
           MOVE "KEPT" TO HR
           WRITE HR
           CLOSE H
           OPEN INPUT H
           SORT SW ON ASCENDING KEY SK
               INPUT PROCEDURE IS FEED
               GIVING G
           DISPLAY "AFTER THE SORT TO G"
           READ H
               AT END DISPLAY "EMPTY"
               NOT AT END DISPLAY HR
           END-READ
           CLOSE H
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "2NEW" TO SR
           RELEASE SR
           MOVE "1NEW" TO SR
           RELEASE SR.
