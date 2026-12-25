      *>--- conformance-case
      *> id: pb1173-sort-file-key-variable-group
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: sort_key_beside_a_variable_length_group
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 d) (§2014:14.9.36.2 SR6 d)): "A key data
      *> item shall not be a variable-length group, an
      *> occurs-depending-on data item, a dynamic-length elementary item
      *> or an item subordinate to a dynamic-capacity table." KVG is a
      *> variable-length group: an item subordinate to it is a
      *> dynamic-length elementary item (§2023:8.5.1.12.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKVGR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkvgr.tmp".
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
<<         SORT SW ON ASCENDING KEY KVG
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
