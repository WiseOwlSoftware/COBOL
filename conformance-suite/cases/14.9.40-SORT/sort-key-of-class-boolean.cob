      *>--- conformance-case
      *> id: sort-key-of-class-boolean
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort_key_of_the_record
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 c) (§2014:14.9.36.2 SR6 c), §2002:14.8.36.2
      *> SR6 c)): "Key data items shall not be of the class boolean" is
      *> common to the three texts. KB is of class boolean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKBOO.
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
<<         SORT SW ON ASCENDING KEY KB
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
