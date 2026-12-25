      *>--- conformance-case
      *> id: same_as_without_a_cycle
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
      *> The control of g2-same-as-cycle-subject: the same program with
      *> the violation removed (one of the two entries describes its
      *> own item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C068.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 SAME AS B1.
       01  B1 PIC X.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
