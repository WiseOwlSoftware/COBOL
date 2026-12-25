      *>--- conformance-case
      *> id: r02-inspect-replacing-literal-sizes
      *> rules: [2002-SR-14.8.21.2-6, 2014-SR-14.9.21.2-6,
      *>    SR-14.9.22.3-6, 1985-SR-VI.6.18.3-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: r02-inspect-replacing-literal-sizes-control
      *>---
      *> §2002:14.8.21.2 SR6: "When both literal-1 and literal-3 are
      *> specified, they shall be the same size except when literal-3
      *> is a figurative constant, in which case it is expanded or
      *> contracted to be the size of literal-1."
      *> Literal-1 is two characters long and literal-3 one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02L6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       M.
<<         INSPECT V REPLACING ALL "AB" BY "C".
           STOP RUN.
