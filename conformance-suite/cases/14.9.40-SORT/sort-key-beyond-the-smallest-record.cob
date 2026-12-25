      *>--- conformance-case
      *> id: sort-key-beyond-the-smallest-record
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort_key_within_the_smallest_record
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 g) (§2014:14.9.36.2 SR6 g), §2002:14.8.36.2
      *> SR6 g)): with variable-length records the keys "shall be
      *> contained within the first x bytes of the record, where x is
      *> the number of bytes of the minimum record size". The minimum is
      *> 2, and K2 is bytes 3 and 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKBEY.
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
<<         SORT SW ON ASCENDING KEY K2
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
