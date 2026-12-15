      *>--- conformance-case
      *> id: pb7030_index_data_item_compare_85
      *> rules: [1985-GR-VI.6.3.1.1.3-3]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.3 GR3 - a relation test may be made between an
      *> index data item and an index-name or another index data item;
      *> the actual values are compared without conversion. SET stores
      *> the occurrence number's index value into the index data item
      *> (§1985:VI.6.23.4 GR3 format 1: the index value
      *> corresponds to the occurrence number). L1: IX1, set from index
      *> I at occurrence 2, equals I. L2: IX2, set from I at occurrence
      *> 3, differs from IX1. L3: IX1 equals a second index data
      *> item IX3 that received the same value. L4: IX2 is not equal to I
      *> once I moves back to occurrence 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030B2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX1 USAGE INDEX.
       01  IX2 USAGE INDEX.
       01  IX3 USAGE INDEX.
       01  T.
           05  TE PIC X OCCURS 4 INDEXED BY I.
       PROCEDURE DIVISION.
       P1.
           SET I TO 2.
           SET IX1 TO I.
           SET I TO 3.
           SET IX2 TO I.
           SET I TO 2.
           SET IX3 TO I.
           IF IX1 = I DISPLAY "L1 EQUAL" ELSE DISPLAY "L1 NOT".
           IF IX2 NOT = IX1 DISPLAY "L2 UNEQUAL" ELSE DISPLAY "L2 NOT".
           IF IX1 = IX3 DISPLAY "L3 EQUAL" ELSE DISPLAY "L3 NOT".
           IF IX2 NOT = I DISPLAY "L4 UNEQUAL" ELSE DISPLAY "L4 NOT".
           STOP RUN.
