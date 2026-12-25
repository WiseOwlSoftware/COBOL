      *>--- conformance-case
      *> id: sort_key_beside_variable_length_groups
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of the refused tests that name it: the same program
      *> with K1, a numeric item outside every table, as the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkvar.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC 9.
          05 CNT PIC 9.
          05 KVG.
             10 KD PIC X DYNAMIC LENGTH LIMIT IS 3.
          05 KODO.
             10 KE PIC X OCCURS 1 TO 3 TIMES DEPENDING ON CNT.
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
           MOVE 2 TO K1
           MOVE 1 TO CNT
           MOVE "KL" TO KD
           MOVE "x" TO KE (1)
           RELEASE SR
           MOVE 1 TO K1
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
