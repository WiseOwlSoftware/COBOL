      *>--- conformance-case
      *> id: pb5760-release-resume-ends-sort
      *> rules: [2002-GR-14.8.36.3-16, 2002-GR-13.16.41.3-14,
      *>    2014-GR-13.18.43.3-14, 2014-GR-14.6.12.1.5-T14.117,
      *>    2014-GR-14.6.12.1.5-T14.121, 2002-GR-14.5.12.1.5-T14.110,
      *>    2002-GR-14.5.12.1.5-T14.106]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
       >>TURN EC-SORT-MERGE CHECKING ON
      *> §2002:14.8.36.3 GR16 - "If a USE procedure invoked while a
      *> format 1 SORT statement is active does not complete normally,
      *> the SORT statement is terminated."
      *>  . The first RELEASE gives a 9-character record to an SD of 2
      *>    to 5 characters: EC-SORT-MERGE-RELEASE (§2002:13.16.41.3
      *>    GR14), and D-R runs while the SORT is active.
      *>  . §2002:14.5.12.1.1: a RESUME executed in the declarative
      *>    means it does not complete normally, so GR16 terminates the
      *>    SORT. The bad RELEASE is the last statement of FEED, so
      *>    whether termination is at once or after the RESUME reaches
      *>    the end of FEED, DRAIN never runs ("DRAIN" is not shown) and
      *>    control goes on after the SORT statement ("END").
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
          05 R3-H PIC 99.
          05 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01 VLEN PIC 99.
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
           MOVE "99999" TO R3. MOVE 9 TO VLEN.
           RELEASE R3.
       DRAIN.
           DISPLAY "DRAIN".
