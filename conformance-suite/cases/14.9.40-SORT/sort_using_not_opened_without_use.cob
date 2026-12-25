      *>--- conformance-case
      *> id: sort_using_not_opened_without_use
      *> rules: [GR-14.9.40.4-12, 2014-GR-14.9.36.3-12,
      *>    2002-GR-14.8.36.3-11]
      *> accept: {from: 2002}
      *> requires: [A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.3 GR11 (§2014:14.9.36.3 GR12, §2023:14.9.40.4
      *> GR12): if a nonfatal exception condition exists as a result
      *> of the implicit OPEN of a USING file "and there is an
      *> applicable USE procedure that completes normally or if
      *> there is no applicable USE procedure, the SORT statement
      *> continues as if the exception condition did not exist."
      *> H holds the physical file of G open, so the OPEN of G gives
      *> 61, condition EC-I-O-FILE-SHARING. No USE procedure applies
      *> to it: the only one is for EC-I-O-LOGIC-ERROR. The SORT
      *> continues with its implicit READ, which finds the file not
      *> open: status 47, a logic error. The procedure shows it and
      *> ends with RESUME.
      *> Fails if the SORT, or the run unit, ends at the status 61: the
      *> procedure is then not executed. sort_using_file_not_opened
      *> has the USE procedure that completes normally.
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUSINOU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "susinouw.tmp".
           SELECT H ASSIGN TO "susinoug.dat"
               SHARING WITH NO OTHER.
           SELECT G ASSIGN TO "susinoug.dat" FILE STATUS IS SG.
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
       01 E PIC X.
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
           MOVE "9HLD" TO HR
           WRITE HR
           CLOSE H
           OPEN INPUT H
           SORT SW ON ASCENDING KEY SK
               USING G
               OUTPUT PROCEDURE IS SHOW
           DISPLAY "AFTER THE SORT OF G"
           CLOSE H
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
