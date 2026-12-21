      *>--- conformance-case
      *> id: GR-14_9_2_4-3
      *> rules: [GR-14.9.2.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.2.4 GR3 (ADD statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.2.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 ITM-A PIC 9(3) VALUE 12.
          05 ITM-B PIC 9(3) VALUE 5.
          05 ITM-C PIC 9(3) VALUE 7.
       01 DST.
          05 ITM-A PIC 9(3) VALUE 100.
          05 ITM-B PIC 9(3) VALUE 20.
          05 ITM-D PIC 9(3) VALUE 3.
       PROCEDURE DIVISION.
           ADD CORRESPONDING SRC TO DST
           DISPLAY ITM-A OF DST
           DISPLAY ITM-B OF DST
           DISPLAY ITM-D OF DST
           DISPLAY ITM-A OF SRC
           DISPLAY ITM-C OF SRC
           STOP RUN.
