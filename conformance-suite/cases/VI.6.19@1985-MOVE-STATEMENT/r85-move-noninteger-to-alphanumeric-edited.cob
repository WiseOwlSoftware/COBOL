      *>--- conformance-case
      *> id: r85-move-noninteger-to-alphanumeric-edited
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-move-noninteger-to-alphanumeric-edited-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR3c: "A noninteger numeric literal or a
      *> noninteger numeric data item must not be moved to an
      *> alphanumeric or alphanumeric edited data item." GR6, table 1,
      *> says No.
      *> A noninteger numeric item is moved to an alphanumeric edited
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1.5.
       01  I PIC 99 VALUE 15.
       01  R PIC X/X.
       PROCEDURE DIVISION.
       P1.
<<         MOVE N TO R.
           DISPLAY R.
           STOP RUN.
