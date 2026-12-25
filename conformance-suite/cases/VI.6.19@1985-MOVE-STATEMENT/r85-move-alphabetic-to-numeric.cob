      *>--- conformance-case
      *> id: r85-move-alphabetic-to-numeric
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-move-alphabetic-to-numeric-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR3a: "The figurative constant SPACE, an
      *> alphanumeric edited data item, or an alphabetic data item must
      *> not be moved to a numeric or numeric edited data item." GR6,
      *> table 1, says No.
      *> An alphabetic item is moved to a numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3).
       01  S PIC A(3) VALUE "ABC".
       01  X PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P1.
<<         MOVE S TO N.
           DISPLAY G.
           STOP RUN.
