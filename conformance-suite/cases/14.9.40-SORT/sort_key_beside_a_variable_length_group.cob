      *>--- conformance-case
      *> id: sort_key_beside_a_variable_length_group
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The legal program of pb1173-sort-file-key-variable-group: the
      *> key K1 stands before the variable-length group. §2023:14.9.40.3
      *> SR6 d).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKVGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkvgc.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC 9.
          05 KVG.
             10 KD PIC X DYNAMIC LENGTH LIMIT IS 3.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY K1
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE 2 TO K1
           MOVE "KLM" TO KD
           RELEASE SR
           MOVE 1 TO K1
           MOVE "Z" TO KD
           RELEASE SR.
       SHOW.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY K1 (1:1)
               END-RETURN
           END-PERFORM.
