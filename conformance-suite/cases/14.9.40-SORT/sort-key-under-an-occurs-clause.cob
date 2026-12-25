      *>--- conformance-case
      *> id: sort-key-under-an-occurs-clause
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: sort_key_beside_tables
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.2 SR6 (§2023:14.9.40.3 SR6), the rules for the
      *> key data items of a file SORT: f) "None of the data items
      *> identified by key data-names may be described by an entry that
      *> either contains an OCCURS clause or is subordinate to an entry
      *> that contains an OCCURS clause."
      *> KU is subordinate to KT, which has the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKFU.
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
<<         SORT SW ON ASCENDING KEY KU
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
