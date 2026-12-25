      *>--- conformance-case
      *> id: move-binary-to-national
      *> rules: [2014-SR-14.9.24.2-8, SR-14.9.25.3-8,
      *>    2002-SR-14.8.24.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-binary-long-to-alphanumeric-control
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR8, of a sender of usage binary-char,
      *> binary-short, binary-long or binary-double: "identifier-2
      *> shall reference a numeric or numeric-edited item."
      *> §2014:14.9.24.2 SR8 is the same, and §2002:14.8.24.2 SR8 opens
      *> with the same rule.
      *> W-N is national, which the table of moves would admit for an
      *> integer sender. Fails if only alphanumeric receivers are
      *> refused, or if the table alone is applied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVBLNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BL USAGE BINARY-LONG VALUE 42.
       01 W-N PIC N(5).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE W-BL TO W-N.
           STOP RUN.
