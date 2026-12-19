      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p4
      *> rules: [2002-GR-8.1.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p4 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> usage display data uses the alphanumeric coded character set,
      *> usage national the national one; they may be distinct coded
      *> character sets; what the text leaves to the implementor, which
      *> this test does not show: "The characters of the alphanumeric
      *> coded character set and the characters of the national coded
      *> character set may, but need not be, disjoint sets" leaves open
      *> whether H,E,L,O have national counterparts, so HELLO/SAME/EQ
      *> may differ; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSETS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC X(5) USAGE DISPLAY VALUE "HELLO".
       01 N-ITEM PIC N(5) USAGE NATIONAL.
       01 LEN-ITEM PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION NATIONAL-OF(A-ITEM) TO N-ITEM
           MOVE FUNCTION LENGTH(A-ITEM) TO LEN-ITEM
           DISPLAY LEN-ITEM
           MOVE FUNCTION LENGTH(N-ITEM) TO LEN-ITEM
           DISPLAY LEN-ITEM
           STOP RUN.
