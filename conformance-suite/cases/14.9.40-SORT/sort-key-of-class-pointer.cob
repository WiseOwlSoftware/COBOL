      *>--- conformance-case
      *> id: sort-key-of-class-pointer
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: sort_key_beside_a_pointer
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.2 SR6 (§2023:14.9.40.3 SR6), the rules for the
      *> key data items of a file SORT: c) "Key data items shall not be
      *> of the class boolean, object, or pointer."
      *> SP is a data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKFP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkptr.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC 9.
       01 SP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SORT SW ON ASCENDING KEY SP
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           CONTINUE.
       SHOW.
           DISPLAY "SHOW".
