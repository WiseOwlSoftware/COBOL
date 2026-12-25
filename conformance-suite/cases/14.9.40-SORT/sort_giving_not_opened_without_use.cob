      *>--- conformance-case
      *> id: sort_giving_not_opened_without_use
      *> rules: [GR-14.9.40.4-15, 2014-GR-14.9.36.3-15,
      *>    2002-GR-14.8.36.3-14]
      *> accept: {from: 2002}
      *> requires: [A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR15 (§2014:14.9.36.3 GR15, §2002:14.8.36.3
      *> GR14): if a nonfatal exception condition exists for the GIVING
      *> file as a result of its implicit OPEN "and there is an
      *> applicable USE procedure that completes normally, or no
      *> applicable USE procedure is available, the SORT statement
      *> continues."
      *> H holds the physical file of G open, so the OPEN of G gives 61,
      *> condition EC-I-O-FILE-SHARING. No USE procedure applies to it:
      *> the only one is for EC-I-O-LOGIC-ERROR. The SORT continues with
      *> its implicit WRITE, which finds the file not open: status 48, a
      *> logic error. The procedure shows it and ends with RESUME.
      *> Fails if the SORT ends at the status 61: the procedure is then
      *> not executed. sort_giving_file_not_opened has the USE procedure
      *> that completes normally.
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGIVNOU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "sgivnouw.tmp".
           SELECT H ASSIGN TO "sgivnoug.dat"
               SHARING WITH NO OTHER.
           SELECT G ASSIGN TO "sgivnoug.dat" FILE STATUS IS SG.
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
       UL SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
       UL-P.
           DISPLAY "LOGIC ERROR " SG
           RESUME AT NEXT STATEMENT.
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
           MOVE "1NEW" TO SR
           RELEASE SR.
