      *>--- conformance-case
      *> id: same_as_not_the_enclosing_group
      *> rules: [SR-13.18.49.3-3, 2014-SR-13.18.49.2-3,
      *>    2002-SR-13.16.47.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR3: "Neither the description of data-name-1
      *> nor the description of any data items subordinate to the
      *> subject of the entry shall directly or indirectly contain a
      *> SAME AS clause that references the subject of the entry or any
      *> group item to which this entry is subordinate."
      *> The control of 2002-SR-13_16_47_2-3: the same program with the
      *> violation removed (data-name-1 is the sibling item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C067.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 A-1 PIC X.
          05 A-2 SAME AS A-1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
