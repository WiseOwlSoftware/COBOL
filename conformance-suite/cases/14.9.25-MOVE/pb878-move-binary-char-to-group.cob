      *>--- conformance-case
      *> id: pb878-move-binary-char-to-group
      *> rules: [2014-SR-14.9.24.2-8, SR-14.9.25.3-8,
      *>    2002-SR-14.8.24.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-binary-char-to-alphanumeric-control
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR8, of a sender of usage binary-char,
      *> binary-short, binary-long or binary-double: "identifier-2
      *> shall reference a numeric or numeric-edited item."
      *> §2014:14.9.24.2 SR8 is the same, and §2002:14.8.24.2 SR8 opens
      *> with the same rule.
      *> G is a group item, which is neither. Fails if a MOVE to a
      *> group item is taken for a group move and not checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB878NBG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BC USAGE BINARY-CHAR VALUE 65.
       01 G.
          05 GX PIC X(4).
       PROCEDURE DIVISION.
<<         MOVE BC TO G
           DISPLAY "G=[" G "]"
           STOP RUN.
