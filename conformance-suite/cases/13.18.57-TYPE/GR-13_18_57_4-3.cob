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
      *> W-GRP is of a group type: "the content of the literal associated
      *> with that VALUE clause is used", RR34 and not QQ12. W-OWN writes
      *> no VALUE clause and has that of the type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-NAME TYPEDEF PIC X(5) VALUE "HELLO".
       01 T-NUM TYPEDEF PIC 9(3) VALUE 42.
       01 W-NAME TYPE T-NAME VALUE "WORLD".
       01 W-NUM TYPE T-NUM VALUE 7.
       01 T-GRP TYPEDEF VALUE "QQ12".
          05 H1 PIC X(2).
          05 H2 PIC 9(2).
       01 W-GRP TYPE T-GRP VALUE "RR34".
       01 W-OWN TYPE T-GRP.
       01  W-NAME-E PIC X(5).
       01  W-NUM-E PIC X(3).
       PROCEDURE DIVISION.
           MOVE W-NAME TO W-NAME-E
           DISPLAY W-NAME-E
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           DISPLAY W-GRP
           DISPLAY W-OWN
           STOP RUN.
