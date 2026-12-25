      *>--- conformance-case
      *> id: message-tag-refused-sort-file-key
      *> rules: [SR-14.9.40.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: sort_key_not_of_the_message_tag_file
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 c): "Key data items shall not be of the
      *> class boolean, message-tag, object, or pointer." SMT is a
      *> message tag, at level 1 as a file section demands
      *> (§2023:13.18.60.3 SR14).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKTAGR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "srtktagr1.tmp".
           SELECT S2 ASSIGN TO "srtktagr2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 K1 PIC 9.
       SD S2.
       01 SMT USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SORT S2 ON ASCENDING KEY SMT
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE 1 TO K1
           RELEASE K1.
       SHOW.
           RETURN S2
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "ONE RECORD"
           END-RETURN.
