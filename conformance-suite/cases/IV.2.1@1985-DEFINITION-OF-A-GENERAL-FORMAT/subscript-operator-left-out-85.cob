      *>--- conformance-case
      *> id: subscript-operator-left-out-85
      *> rules: [1985-SR-IV.2.1.7-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: subscript-operator-left-out-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.2.1.7 p1: the special character words "when appearing
      *> in formats, although not underlined, are required when such
      *> portions of the formats are used". A subscript is a data-name,
      *> with + or - and an integer where one is added or subtracted
      *> (§1985:IV.4.3.8.2.2). The marked line has the integer without
      *> the operator; E has one dimension, so 1 is no second subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "PQRS".
           05  E PIC X OCCURS 4 TIMES.
       01  I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         DISPLAY E (I 1).
           STOP RUN.
