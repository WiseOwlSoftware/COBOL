      *>--- conformance-case
      *> id: sort-key-not-of-the-record
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort_key_of_the_record
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 a) (§2014:14.9.36.2 SR6 a), §2002:14.8.36.2
      *> SR6 a)): "The data items identified by key data-names shall be
      *> described in records associated with file-name-1." WK is an
      *> item of the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKWS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkrec.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC 9.
          05 KB PIC 1.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       01 WK PIC X VALUE "W".
       PROCEDURE DIVISION.
       MAIN-P.
<<         SORT SW ON ASCENDING KEY WK
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE 2 TO K1
           MOVE B"0" TO KB
           RELEASE SR
           MOVE 1 TO K1
           MOVE B"1" TO KB
           RELEASE SR.
       SHOW.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY K1 (1:1) WK
               END-RETURN
           END-PERFORM.
