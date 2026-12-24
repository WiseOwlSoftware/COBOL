      *>--- conformance-case
      *> id: r85-unstring-tallying-not-integer
      *> rules: [1985-SR-VI.6.27.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.27.3 SR4: "Identifier-6 and identifier-8 must
      *> reference integer data items (except that the symbol 'P' may
      *> not be used in the PICTURE character-string)."
      *> K, the operand of TALLYING IN, is described PIC 9V9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85UTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(5) VALUE "AB*CD".
       01  R1 PIC X(2).
       01  R2 PIC X(2).
       01  K PIC 9V9 VALUE ZERO.
       PROCEDURE DIVISION.
       M.
           UNSTRING S DELIMITED BY "*"
               INTO R1 R2 TALLYING IN K.
           STOP RUN.
