      *>--- conformance-case
      *> id: r85-string-into-justified
      *> rules: [1985-SR-VI.6.25.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.25.3 SR4: "Identifier-3 must not represent an
      *> edited data item and must not be described with the JUSTIFIED
      *> clause."
      *> The receiving item is described with the JUSTIFIED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85SJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  J PIC X(4) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       M.
           STRING "AB" DELIMITED BY SIZE INTO J.
           STOP RUN.
