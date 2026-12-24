      *>--- conformance-case
      *> id: r02-unstring-into-scaled
      *> rules: [2002-SR-14.8.44.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.2 SR4: "Identifier-4 shall be described
      *> implicitly or explicitly as usage display and category
      *> alphabetic, alphanumeric, or numeric; or as usage national and
      *> category national or numeric. Numeric items shall not be
      *> specified with the symbol 'P' in their picture
      *> character-string."
      *> K, the receiving item, is numeric and its picture holds the
      *> symbol 'P'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02US.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(5) VALUE "12*34".
       01  R1 PIC X(2).
       01  R2 PIC X(2).
       01  K PIC 9P.
       PROCEDURE DIVISION.
       M.
           UNSTRING S DELIMITED BY "*" INTO R1 K.
           STOP RUN.
