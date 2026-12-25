      *>--- conformance-case
      *> id: GR-14_9_2_4-3
      *> rules: [GR-14.9.2.4-3, 2014-GR-14.9.2.3-3, GR-14.7.6-p1,
      *>    2014-GR-14.7.5-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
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
       01  ITM-A-E1 PIC ZZ9.
       01  ITM-B-E1 PIC ZZ9.
       01  ITM-D-E1 PIC ZZ9.
       01  ITM-A-E2 PIC ZZ9.
       01  ITM-C-E1 PIC ZZ9.
       PROCEDURE DIVISION.
           ADD CORRESPONDING SRC TO DST
           MOVE ITM-A OF DST TO ITM-A-E1
           DISPLAY ITM-A-E1
           MOVE ITM-B OF DST TO ITM-B-E1
           DISPLAY ITM-B-E1
           MOVE ITM-D OF DST TO ITM-D-E1
           DISPLAY ITM-D-E1
           MOVE ITM-A OF SRC TO ITM-A-E2
           DISPLAY ITM-A-E2
           MOVE ITM-C OF SRC TO ITM-C-E1
           DISPLAY ITM-C-E1
           STOP RUN.
