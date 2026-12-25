      *>--- conformance-case
      *> id: same_as_item_without_the_record_type
      *> rules: [SR-13.18.49.3-4, 2014-SR-13.18.49.2-4,
      *>    2002-SR-13.16.47.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR4: "The description of data-name-1,
      *> including its subordinate data items, shall not contain a TYPE
      *> clause that references the record to which this entry is
      *> subordinate."
      *> The control of l1c27-same-as-type-of-enclosing-record: the
      *> same program with the violation removed (the member of the
      *> type describes its own item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C069.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 A PIC X.
          05 B PIC X.
       01 X TYPE T.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
