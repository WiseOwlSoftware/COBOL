      *>--- conformance-case
      *> id: pb1173-sort-file-key-pointer
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort_key_not_of_the_pointer_file
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 c): "Key data items shall not be of the
      *> class boolean, message-tag, object, or pointer."
      *> (§2014:14.9.36.2 SR6 c) and §2002:14.8.36.2 SR6 c) without
      *> message-tag.) SPR is a pointer, at level 1 as a file section
      *> demands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKPTRR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "srtkptrr1.tmp".
           SELECT S2 ASSIGN TO "srtkptrr2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 K1 PIC 9.
       SD S2.
       01 SPR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SORT S2 ON ASCENDING KEY SPR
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
