      *>--- conformance-case
      *> id: r85-unstring-delimited-by-all-figurative
      *> rules: [1985-SR-VI.6.27.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.27.3 SR1: "Literal-1 and literal-2 must be
      *> nonnumeric literals and neither can be a figurative constant
      *> that begins with the word ALL."
      *> The first ALL is the phrase of the DELIMITED BY phrase; the
      *> second begins a figurative constant, which is not a legal
      *> literal-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85UA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(5) VALUE "AB*CD".
       01  R1 PIC X(2).
       01  R2 PIC X(2).
       PROCEDURE DIVISION.
       M.
           UNSTRING S DELIMITED BY ALL ALL "*" INTO R1 R2.
           STOP RUN.
