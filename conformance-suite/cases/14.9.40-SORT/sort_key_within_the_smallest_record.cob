      *>--- conformance-case
      *> id: sort_key_within_the_smallest_record
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of sort-key-beyond-the-smallest-record: the
      *> records have two to four characters, and the key K1 is the
      *> first two.
      *> §2023:14.9.40.3 SR6 g) (§2014:14.9.36.2 SR6 g), §2002:14.8.36.2
      *> SR6 g)). The records come in the order of K1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKMIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkmin.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW
           RECORD IS VARYING IN SIZE FROM 2 TO 4 CHARACTERS.
       01 SA PIC X(2).
       01 SB.
          05 K1 PIC 9(2).
          05 K2 PIC 9(2).
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY K1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE "2234" TO SB
           RELEASE SB
           MOVE "1145" TO SB
           RELEASE SB.
       SHOW.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY SB
               END-RETURN
           END-PERFORM.
