      *>--- conformance-case
      *> id: r02-inspect-converting-literal-sizes
      *> rules: [2002-SR-14.8.21.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR9: "When both literal-4 and literal-5 are
      *> specified they shall be the same size except when literal-5 is
      *> a figurative constant."
      *> Literal-4 is two characters long and literal-5 one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02L9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       M.
           INSPECT V CONVERTING "AB" TO "C".
           STOP RUN.
