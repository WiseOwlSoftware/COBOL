      *>--- conformance-case
      *> id: sort-key-under-an-occurs-clause
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort_key_in_a_group_without_occurs
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 f) (§2014:14.9.36.2 SR6 f), §2002:14.8.36.2
      *> SR6 f)): "None of the data items identified by key data-names
      *> may be described by an entry that either contains an OCCURS
      *> clause or is subordinate to an entry that contains an OCCURS
      *> clause." K1 has no OCCURS clause of its own; it is subordinate
      *> to T, which has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKUOCR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkuocr.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 T OCCURS 3 TIMES.
             10 K1 PIC 9.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
<<         SORT SW ON ASCENDING KEY K1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE "987" TO SR
           RELEASE SR
           MOVE "123" TO SR
           RELEASE SR.
       SHOW.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY SR
               END-RETURN
           END-PERFORM.
