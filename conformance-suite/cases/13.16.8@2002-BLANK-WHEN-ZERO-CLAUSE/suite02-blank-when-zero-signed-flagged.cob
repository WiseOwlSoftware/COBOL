      *>--- conformance-case
      *> id: suite02-blank-when-zero-signed-flagged
      *> rules: [2002-SR-13.16.8.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-blank-when-zero-signed-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.4.3 SR1: "The BLANK WHEN ZERO clause can be
      *> specified only for an elementary item whose PICTURE is
      *> specified as numeric or numeric edited (see page VI-29,"
      *> §2002:13.16.8.2 SR1: "The BLANK WHEN ZERO clause may be
      *> specified only for an elementary item described by its picture
      *> character-string as category numeric-edited or as numeric
      *> without the picture symbol 'S'."
      *> The line whose sequence number area reads << writes BLANK WHEN
      *> ZERO on a numeric item whose picture holds S, the one
      *> violation at 2002; it is legal at 85, where the same program
      *> is the 85 test of that rule. Its control suite02-blank-when-
      *> zero-signed-control is the program with the item's picture
      *> without the symbol S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2BWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N2 PIC S9(4) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
