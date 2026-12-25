      *>--- conformance-case
      *> id: sort_key_beside_a_pointer
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> sort-key-of-class-pointer:
      *> the same program with K1, a numeric item, as the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKPTR.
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
           SORT SW ON ASCENDING KEY K1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           CONTINUE.
       SHOW.
           DISPLAY "SHOW".
