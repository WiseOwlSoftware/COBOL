      *>--- conformance-case
      *> id: condition-name-qualified-by-its-cd-name-85
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [communication-facility-removed-2014]
      *>---
      *> §1985:IV.4.3.8.1 SR3 lets a reference "be made unique by
      *> mentioning one or more of the higher level names in the
      *> hierarchy". Format 1 of the qualification formats qualifies a
      *> data-name or a condition-name by a cd-name.
      *> K and its condition-name K-ON stand in the record of the
      *> communication description entry CD-ONE and in WS-REC. The K of
      *> CD-ONE receives Y and that of WS-REC holds N, so K-ON is true
      *> in the first and false in the second. A compiler that takes
      *> both references for one item shows equal states.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  K PIC X VALUE "N".
               88  K-ON VALUE "Y".
       COMMUNICATION SECTION.
       CD  CD-ONE FOR INPUT.
       01  CD-ONE-REC.
           05  K PIC X.
               88  K-ON VALUE "Y".
           05  FILLER PIC X(86).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Y" TO K OF CD-ONE.
           IF K-ON OF CD-ONE DISPLAY "CD ON" ELSE DISPLAY "CD OFF".
           IF K-ON IN WS-REC DISPLAY "WS ON" ELSE DISPLAY "WS OFF".
           STOP RUN.
