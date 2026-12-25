      *>--- conformance-case
      *> id: sort_key_beside_tables
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of the refused tests that name it: the same program
      *> with K1, a numeric item outside every table, as the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKFIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkfix.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC 9.
          05 KOCC PIC 9 OCCURS 2 TIMES.
          05 KT OCCURS 2 TIMES.
             10 KU PIC 9.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       01 K-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY K1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE 21111 TO SR
           RELEASE SR
           MOVE 13333 TO SR
           RELEASE SR.
       SHOW.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END
                       MOVE K1 TO K-E
                       DISPLAY "KEY " K-E
               END-RETURN
           END-PERFORM.
