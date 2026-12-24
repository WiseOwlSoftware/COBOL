      *>--- conformance-case
      *> id: GR-13_18_57_4-3
      *> rules: [GR-13.18.57.4-3, 2014-GR-13.18.57.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR3 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.57.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-NAME TYPEDEF PIC X(5) VALUE "HELLO".
       01 T-NUM TYPEDEF PIC 9(3) VALUE 42.
       01 W-NAME TYPE T-NAME VALUE "WORLD".
       01 W-NUM TYPE T-NUM VALUE 7.
       01  W-NAME-E PIC X(5).
       01  W-NUM-E PIC X(3).
       PROCEDURE DIVISION.
           MOVE W-NAME TO W-NAME-E
           DISPLAY W-NAME-E
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           STOP RUN.
