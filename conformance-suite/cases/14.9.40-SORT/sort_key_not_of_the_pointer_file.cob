      *>--- conformance-case
      *> id: sort_key_not_of_the_pointer_file
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of pb1173-sort-file-key-pointer: the sort file
      *> that is sorted has a key of class numeric; the record of the
      *> other one is a pointer. §2023:14.9.40.3 SR6 c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKPTRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "srtkptrc1.tmp".
           SELECT S2 ASSIGN TO "srtkptrc2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 K1 PIC 9.
       SD S2.
       01 SPR USAGE POINTER.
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
