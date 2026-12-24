      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p4
      *> rules: [2002-GR-8.1.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.1.1 p4: "The runtime computer's coded character set
      *> consists of a coded character set used to represent data
      *> described as usage display and a coded character set used to
      *> represent data described as usage national". Which characters
      *> the two sets hold and how is the implementor's. An item of
      *> five characters is converted to an item of usage national, and
      *> the LENGTH function counts the characters of each: 5 and 5.
      *> A compiler that has no set of its own for usage national and
      *> counts the bytes of that item displays another number on the
      *> second line.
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
