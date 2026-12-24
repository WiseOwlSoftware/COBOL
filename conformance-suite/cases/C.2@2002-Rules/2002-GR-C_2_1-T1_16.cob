      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_16
      *> rules: [2002-GR-C.2.1-T1.16, 2014-GR-B.3.1-T1.33,
      *>    2014-GR-B.3.1-T1.57]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether the Thai letters are extended letters
      *> depends on the implementor-defined compile-time coded
      *> character set (§2002:8.1.2.1 GR4a), so whether these
      *> data-names are accepted is the implementor's; the rule is
      *> about those characters, so no rewrite keeps it.
      *> §2002:C.2.1 Table 1 row 16 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> C.2.1 Table 1 row 16 lists Thai 0E01-0E3A, 0E40-0E4E, 0E50-0E59
      *> only as recommended for identifiers; ก, ข, ฮ, ๙ fall in that
      *> range; what the text leaves to the implementor, which this test
      *> does not show: C.2.1 only recommends this repertoire for
      *> identifiers. Whether a compiler accepts extended letters such
      *> as Thai in user-defined words is the implementor's choice.
      *> Separately, the test DISPLAYs the unedited numeric item
      *> ฮ๙-ITEM; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THAITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ก-ITEM PIC X(5) VALUE "FIRST".
       01 ข-ITEM PIC X(6) VALUE "SECOND".
       01 ฮ๙-ITEM PIC X VALUE "7".
       PROCEDURE DIVISION.
           DISPLAY ก-ITEM.
           DISPLAY ข-ITEM.
           DISPLAY ฮ๙-ITEM.
           MOVE ข-ITEM TO ก-ITEM.
           DISPLAY ก-ITEM.
           STOP RUN.
