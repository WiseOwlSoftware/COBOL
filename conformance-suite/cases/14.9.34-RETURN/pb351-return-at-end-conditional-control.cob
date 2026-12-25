      *>--- conformance-case
      *> id: pb351-return-at-end-conditional-control
      *> rules: [FMT-14.9.34.2, GR-14.5.1-p4, SR-14.5.1-p7,
      *>    SR-14.5.3.2-p1, 2014-GR-14.5-p4, 2014-GR-14.5-p5,
      *>    2014-SR-14.5-p7, 2002-SR-14.4-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb351-return-at-end-conditional: END-IF makes
      *> the IF statement an imperative one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB351NRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB351NRC.TMP".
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
               AT END IF W-E = "N" MOVE "Y" TO W-E END-IF
               NOT AT END DISPLAY "R=" S-KEY
           END-RETURN.
