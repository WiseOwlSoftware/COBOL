      *>--- conformance-case
      *> id: same-as-item-with-a-subordinate-of-the-record-type-flagged
      *> rules: [SR-13.18.49.3-4, 2014-SR-13.18.49.2-4,
      *>    2002-SR-13.16.47.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_item_without_a_subordinate_of_the_record_type
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR4: "The description of data-name-1, including
      *> its subordinate data items, shall not contain a TYPE clause that
      *> references the record to which this entry is subordinate."
      *> (§2014:13.18.49.2 SR4 and §2002:13.16.47.2 SR4 say the same.)
      *> The TYPE clause is in the entry Y, subordinate to data-name-1 X,
      *> and references T, the record of B. Fails if only the entry of
      *> data-name-1 itself is examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SASUBT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05 A PIC X.
<<         05 B SAME AS X.
       01  X.
           05 Y TYPE T.
           05 Z PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
