      *>--- conformance-case
      *> id: sort_key_of_the_record
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of sort-key-not-of-the-record and
      *> sort-key-of-class-boolean: the key K1 is described in the
      *> record of the sort file and is of class alphanumeric.
      *> §2023:14.9.40.3 SR6 a) and c) (§2014:14.9.36.2 SR6,
      *> §2002:14.8.36.2 SR6). The records come in the order of K1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkrec.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KB PIC 1.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       01 WK PIC X VALUE "W".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY K1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE "B" TO K1
           MOVE B"0" TO KB
           RELEASE SR
           MOVE "A" TO K1
           MOVE B"1" TO KB
           RELEASE SR.
       SHOW.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY K1 WK
               END-RETURN
           END-PERFORM.
