      *>--- conformance-case
      *> id: record-that-starts-at-level-05-85
      *> rules: [1985-SR-IV.4.3.2.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: record-that-starts-at-level-05-85-control
      *>---
      *> §1985:IV.4.3.2.1 p1: "Since records are the most inclusive
      *> data items, level-numbers for records start at 01." The first
      *> entry of the section has the level-number 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<         05 A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A.
           STOP RUN.
