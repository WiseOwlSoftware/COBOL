      *>--- conformance-case
      *> id: suite14-floating-continuation-other-symbol
      *> rules: [SR-6.3.5-p4]
      *> flag: {kind: syntax, at: {from: 2023}, why: "The two
      *>    quotation symbols are read in the text"}
      *> control: suite14_floating_continuation_same_symbol
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 p4: "The first non-space character in the
      *> program-text area of the continuation line shall be a quotation
      *> symbol matching the quotation symbol used in the opening
      *> delimiter."
      *> The literal is opened with a quotation mark and its
      *> continuation line begins with an apostrophe.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9A2ZJZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(6) VALUE "ABC"-
<<         'DEF'.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
           STOP RUN.
