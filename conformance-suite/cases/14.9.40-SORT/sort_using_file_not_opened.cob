      *>--- conformance-case
      *> id: sort_using_file_not_opened
      *> rules: [GR-14.9.40.4-12, 2014-GR-14.9.36.3-12,
      *>    2002-GR-14.8.36.3-11]
      *> accept: {from: 2002}
      *> requires: [A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if the SORT takes records of a USING file that its
      *> implicit OPEN did not open, or if an absent file ends the SORT.
      *> §2023:14.9.40.4 GR12 (§2014:14.9.36.3 GR12, §2002:14.8.36.3
      *> GR11): each file is opened "as if an OPEN statement with the
      *> INPUT phrase" were executed, and its USE procedures are
      *> executed.
      *> H holds the physical file of G open for itself: status 61, a
      *> nonfatal condition, and the procedure completes normally. Any
      *> later status of G is taken with RESUME. No record of G, whose
      *> text is 9HLD, is sorted.
      *> A is an OPTIONAL file that is not present: its OPEN has the
      *> status 05 and its first READ the at end condition, so the SORT
      *> goes on with K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUSINOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "susinopw.tmp".
           SELECT H ASSIGN TO "susinopg.dat"
               SHARING WITH NO OTHER.
           SELECT G ASSIGN TO "susinopg.dat" FILE STATUS IS SG.
           SELECT OPTIONAL A ASSIGN TO "susinopa.dat"
               FILE STATUS IS SA.
           SELECT K ASSIGN TO "susinopk.dat".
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
       FD A.
       01 AR PIC X(4).
       FD K.
       01 KR PIC X(4).
       WORKING-STORAGE SECTION.
       01 SG PIC XX.
       01 SA PIC XX.
       01 E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UG SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       UG-P.
           IF SG = "61"
               DISPLAY "USE G 61"
           ELSE
               RESUME AT NEXT STATEMENT
           END-IF.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT H
           MOVE "9HLD" TO HR
           WRITE HR
           CLOSE H
           OPEN OUTPUT K
           MOVE "2KEY" TO KR
           WRITE KR
           MOVE "1KEY" TO KR
           WRITE KR
           CLOSE K
           OPEN INPUT H
           SORT SW ON ASCENDING KEY SK
               USING G
               OUTPUT PROCEDURE IS SHOW
           DISPLAY "AFTER THE SORT OF G"
           CLOSE H
           SORT SW ON ASCENDING KEY SK
               USING A K
               OUTPUT PROCEDURE IS SHOW
           DISPLAY "AFTER THE SORT OF A AND K"
           STOP RUN.
       SHOW SECTION.
       SHOW-P.
           MOVE "N" TO E
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY SR
               END-RETURN
           END-PERFORM.
