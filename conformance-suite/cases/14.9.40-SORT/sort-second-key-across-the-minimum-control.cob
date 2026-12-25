      *>--- conformance-case
      *> id: sort-second-key-across-the-minimum-control
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6, 1985-SR-XI.4.4.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of sort-second-key-across-the-minimum: the keys are
      *> K1 and K2, the bytes 1 and 2 of records of at least three. K1
      *> is equal in both records, so K2 gives their order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSKM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtskm.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS.
       01 SA PIC X(3).
       01 SB.
          05 K1 PIC 9.
          05 K2 PIC 9.
          05 K3 PIC 9(2).
          05 FILLER PIC X.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY K1 K2
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "1314X" TO SB
           RELEASE SB
           MOVE "1223X" TO SB
           RELEASE SB.
       SHOW SECTION.
       SHOW-P.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY SB
               END-RETURN
           END-PERFORM.
