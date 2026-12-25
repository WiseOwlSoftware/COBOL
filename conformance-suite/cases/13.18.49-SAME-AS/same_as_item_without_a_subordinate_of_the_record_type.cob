      *>--- conformance-case
      *> id: same_as_item_without_a_subordinate_of_the_record_type
      *> rules: [SR-13.18.49.3-4, 2014-SR-13.18.49.2-4,
      *>    2002-SR-13.16.47.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of
      *> same-as-item-with-a-subordinate-of-the-record-type-flagged: Y,
      *> subordinate to X, is described by a PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SASUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05 A PIC X.
           05 B SAME AS X.
       01  X.
           05 Y PIC X.
           05 Z PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
