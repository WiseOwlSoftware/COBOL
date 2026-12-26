      *>--- conformance-case
      *> id: sort_file_national_sequence_without_for_and_is
      *> rules: [FMT-14.9.40.2, 2014-FMT-14.9.36.1, 2002-FMT-14.8.36.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.2 (§2014:14.9.36.1, §2002:14.8.36.1), format 1:
      *> COLLATING, FOR and IS are optional words, also beside NATIONAL.
      *> N1 orders B before C before A, so the records released as A, C,
      *> B return as B, C, A. Fails if FOR or IS is demanded, or if the
      *> national key takes another sequence than N1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30SNS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET N1 FOR NATIONAL IS N"BCA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "M30SNS.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-REC.
           05  K PIC N.
           05  V PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SF ASCENDING K SEQUENCE NATIONAL N1
               INPUT PROCEDURE FEED
               OUTPUT PROCEDURE DRAIN
           STOP RUN.
       FEED.
           MOVE N"A" TO K
           MOVE "A" TO V
           RELEASE S-REC
           MOVE N"C" TO K
           MOVE "C" TO V
           RELEASE S-REC
           MOVE N"B" TO K
           MOVE "B" TO V
           RELEASE S-REC.
       DRAIN.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY V
               END-RETURN
           END-PERFORM.
