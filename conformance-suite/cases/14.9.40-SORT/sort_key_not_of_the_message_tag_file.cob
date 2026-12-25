      *>--- conformance-case
      *> id: sort_key_not_of_the_message_tag_file
      *> rules: [SR-14.9.40.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> The legal program of message-tag-refused-sort-file-key: the sort
      *> file that is sorted has a key of class numeric; the record of
      *> the other one is a message tag. §2023:14.9.40.3 SR6 c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKTAGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "srtktagc1.tmp".
           SELECT S2 ASSIGN TO "srtktagc2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 K1 PIC 9.
       SD S2.
       01 SMT USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT S1 ON ASCENDING KEY K1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE 1 TO K1
           RELEASE K1.
       SHOW.
           RETURN S1
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "ONE RECORD"
           END-RETURN.
