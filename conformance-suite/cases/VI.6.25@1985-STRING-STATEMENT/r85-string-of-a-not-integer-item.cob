      *>--- conformance-case
      *> id: r85-string-of-a-not-integer-item
      *> rules: [1985-SR-VI.6.25.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.25.3 SR6: "Where identifier-1 or identifier-2 is an
      *> elementary numeric data item, it must be described as an
      *> integer without the symbol 'P' in its PICTURE
      *> character-string."
      *> N is PIC 9V9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C55.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1.2.
       01  O PIC X(10).
       PROCEDURE DIVISION.
       M.
           STRING N DELIMITED BY SIZE INTO O.
           STOP RUN.
