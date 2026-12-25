      *>--- conformance-case
      *> id: numeric_table_remaining_elements_are_spaces
      *> rules: [GR-14.6.9.2-2, 2014-GR-8.5.1.6.3.5.1-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.6.9.2 GR2 (§2014:8.5.1.6.3.5.1 GR2): "If the sending
      *> table has a lower current capacity than the receiving table,
      *> all the remaining elements of the receiving table are space
      *> filled." The elements are numeric. TA has one element, 11, and
      *> TB three, 55 each. The group GB is alphanumeric, so its
      *> characters are displayed: 11 and four spaces. Fails if the
      *> remaining elements are filled with zeros, or left 55.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNMVNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GA.
           05  TA PIC 9(2) OCCURS DYNAMIC FROM 1 TO 5.
       01  GB.
           05  TB PIC 9(2) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 11 TO TA(1)
           MOVE 55 TO TB(1) TB(2) TB(3)
           DISPLAY "[" GB "]"
           MOVE GA TO GB
           DISPLAY "[" GB "]"
           STOP RUN.
