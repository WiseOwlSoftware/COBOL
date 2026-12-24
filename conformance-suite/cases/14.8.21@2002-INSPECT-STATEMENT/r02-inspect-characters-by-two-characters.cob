      *>--- conformance-case
      *> id: r02-inspect-characters-by-two-characters
      *> rules: [2002-SR-14.8.21.2-7]
      *> source-format: fixed
      *> portable: unverified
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
           INSPECT V REPLACING CHARACTERS BY "CD".
           STOP RUN.
