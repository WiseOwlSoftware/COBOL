      *>--- conformance-case
      *> id: pb351-return-at-end-conditional
      *> rules: [FMT-14.9.34.2, GR-14.5.1-p4, SR-14.5.1-p7,
      *>    SR-14.5.3.2-p1, 2014-GR-14.5-p4, 2014-GR-14.5-p5,
      *>    2014-SR-14.5-p7, 2002-SR-14.4-p7, 2002-GR-14.4-p4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the text shows
      *>    that the statement lacks its scope terminator"}
      *> control: pb351-return-at-end-conditional-control
      *> source-format: fixed
      *>---
      *> §2023:14.5.1 (§2014:14.5, §2002:14.4): "Any statement with a
      *> conditional phrase that is not terminated by its explicit
      *> scope terminator is a conditional statement." The word
      *> imperative-statement in a general format "refers to one or
      *> more imperative statements ended either by a separator period
      *> or by any phrase associated with that general format".
      *> §2023:14.9.34.2 has imperative-statement-1 after AT END. The
      *> IF statement there has no END-IF, so it is a conditional
      *> statement, although NOT AT END follows it. (kb/Work PB351)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB351NR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB351NR.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-REC.
           05  S-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "ONE" TO S-KEY.
           RELEASE S-REC.
       DRAIN SECTION.
       DRAIN-P.
           RETURN SF
<<             AT END IF W-E = "N" MOVE "Y" TO W-E
               NOT AT END DISPLAY "R=" S-KEY
           END-RETURN.
