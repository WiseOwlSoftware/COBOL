      *>--- conformance-case
      *> id: same-as-below-an-inner-group-of-the-record
      *> rules: [SR-13.18.49.3-4, 2014-SR-13.18.49.2-4,
      *>    2002-SR-13.16.47.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_below_an_inner_group_without_the_record_type
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR4 (§2014:13.18.49.2 SR4, §2002:13.16.47.2
      *> SR4): "The description of data-name-1, including its
      *> subordinate data items, shall not contain a TYPE clause that
      *> references the record to which this entry is subordinate." B is
      *> subordinate to the record T through the group H, and X, the
      *> data-name-1 of its SAME AS clause, has a TYPE clause that
      *> references T.
      *> Fails if the type-name is compared only with the group directly
      *> above B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEINN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  A PIC X.
           05  H.
<<             10  B SAME AS X.
       01  X TYPE T.
       01  Y TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "PQ" TO Y
           DISPLAY "[" H OF Y "]"
           STOP RUN.
