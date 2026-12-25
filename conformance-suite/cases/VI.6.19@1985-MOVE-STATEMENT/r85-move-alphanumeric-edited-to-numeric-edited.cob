      *>--- conformance-case
      *> id: r85-move-alphanumeric-edited-to-numeric-edited
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-move-alphanumeric-edited-to-numeric-edited-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR3a: "The figurative constant SPACE, an
      *> alphanumeric edited data item, or an alphabetic data item must
      *> not be moved to a numeric or numeric edited data item." GR6,
      *> table 1, says No.
      *> An alphanumeric edited item is moved to a numeric edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MEE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZZ9.
       01  R PIC XX/XX VALUE "12/34".
       01  X PIC X(4) VALUE "0234".
       PROCEDURE DIVISION.
       P1.
<<         MOVE R TO E.
           DISPLAY "[" E "]".
           STOP RUN.
