      *>--- conformance-case
      *> id: sort-second-key-across-the-minimum
      *> rules: [SR-14.9.40.3-6, 2014-SR-14.9.36.2-6,
      *>    2002-SR-14.8.36.2-6, 1985-SR-XI.4.4.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: sort-second-key-across-the-minimum-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 g) (§2014:14.9.36.2 SR6 g), §2002:14.8.36.2
      *> SR6 g), §1985:XI.4.4.3 SR4 f)): with variable-length records
      *> "all the data items identified by key data-names shall be
      *> contained within the first x bytes of the record", x being the
      *> minimum record size. The minimum is 3. K1 is byte 1; K3, the
      *> second key, is the bytes 3 and 4: it begins within the minimum
      *> and ends beyond it.
      *> Fails if a compiler tests the first key only, or where a key
      *> begins and not where it ends.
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
<<         SORT SW ON ASCENDING KEY K1 K3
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
