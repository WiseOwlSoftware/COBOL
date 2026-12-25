      *>--- conformance-case
      *> id: sort_key_in_a_group_without_occurs
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of sort-key-under-an-occurs-clause: the group
      *> T that holds the key has no OCCURS clause. §2023:14.9.40.3 SR6
      *> f).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKUNOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkunoc.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 T.
             10 K1 PIC 9.
          05 FILLER PIC XX.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY K1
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
