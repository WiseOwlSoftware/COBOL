      *>--- conformance-case
      *> id: r02-inspect-characters-by-two-characters
      *> rules: [2002-SR-14.8.21.2-7, 2014-SR-14.9.21.2-7,
      *>    SR-14.9.22.3-7, 1985-SR-VI.6.18.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: r02-inspect-characters-by-two-characters-control
      *>---
      *> §2002:14.8.21.2 SR7: "When the CHARACTERS phrase is specified,
      *> literal-3 shall be one character in length."
      *> Literal-3 is two characters long.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02L7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       M.
<<         INSPECT V REPLACING CHARACTERS BY "CD".
           STOP RUN.
