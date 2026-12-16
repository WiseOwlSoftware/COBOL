      *>--- conformance-case
      *> id: pb5760-release-resume-ends-sort
      *> rules: [2002-GR-14.8.36.3-16, 2002-GR-13.16.41.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether the statements after the RELEASE of FEED run once RESUME has
      *>   returned control is not fixed. §2002:14.8.31.3 GR2 returns control to the
      *>   statement after the RELEASE, the lowest-level statement, "unless general rules
      *>   associated with the applicable statement specify otherwise", while
      *>   §2002:14.8.36.3 GR16 terminates the SORT statement without saying at which point,
      *>   so a conforming implementation may or may not display "AFTER BAD RELEASE".
       >>TURN EC-SORT-MERGE CHECKING ON
      *> §2002:14.8.36.3 GR16 - "If a USE procedure invoked while a
      *> format 1 SORT statement is active does not complete normally,
      *> the SORT statement is terminated."
      *>  . The first RELEASE gives a 9-character record to an SD of 2
      *>    to 5 characters: EC-SORT-MERGE-RELEASE (§2002:13.16.41.3
      *>    GR14), and D-R runs while the SORT is active.
      *>  . §2002:14.5.12.1.1: a RESUME executed in the declarative
      *>    means it does not complete normally, so GR16 terminates the
      *>    SORT. Neither the rest of FEED nor DRAIN runs; control
      *>    goes on after the SORT statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5760A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S3 ASSIGN TO "pb5760a-s3.srt".
       DATA DIVISION.
       FILE SECTION.
       SD S3 RECORD IS VARYING IN SIZE FROM 2 TO 5 CHARACTERS
             DEPENDING ON VLEN.
       01 R3.
          05 R3-H PIC X(2).
          05 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01 VLEN PIC 99.
       01 EOF PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-R SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       D-R-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS(1:21).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT S3 ON ASCENDING KEY R3-H
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "END".
           STOP RUN.
       FEED.
           MOVE "BBBBB" TO R3. MOVE 9 TO VLEN.
           RELEASE R3.
           DISPLAY "AFTER BAD RELEASE".
           MOVE "AAAAA" TO R3. MOVE 3 TO VLEN.
           RELEASE R3.
           DISPLAY "AFTER GOOD RELEASE".
       DRAIN.
           MOVE 0 TO EOF.
           PERFORM UNTIL EOF = 1
             RETURN S3 AT END MOVE 1 TO EOF
               NOT AT END DISPLAY "RET [" R3 "] L=" VLEN
             END-RETURN
           END-PERFORM.
