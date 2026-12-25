      *>--- conformance-case
      *> id: pb236-add-giving-reference-modified
      *> rules: [2002-SR-14.8.2.2-4, 2014-SR-14.9.2.2-4, SR-14.9.2.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb236-add-giving-reference-modified-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.3 (§2014:14.9.2.2, §2002:14.8.2.2) SR4:
      *> identifier-3 shall reference a numeric data item or a
      *> numeric-edited data item. A reference-modified numeric item is
      *> alphanumeric. The control names the whole item. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB236ADDGIVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
<<         ADD 1 2 GIVING N(1:2).
           STOP RUN.
