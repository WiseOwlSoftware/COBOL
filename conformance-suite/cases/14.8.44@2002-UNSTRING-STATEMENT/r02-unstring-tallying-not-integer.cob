      *>--- conformance-case
      *> id: r02-unstring-tallying-not-integer
      *> rules: [2002-SR-14.8.44.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.2 SR5: "Identifier-6 and identifier-8 shall
      *> reference integer data items. The symbol 'P' shall not be used
      *> in the picture character-string."
      *> K, the operand of TALLYING IN, is described PIC 9V9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02VTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(5) VALUE "12*34".
       01  R1 PIC X(2).
       01  R2 PIC X(2).
       01  K PIC 9V9.
       PROCEDURE DIVISION.
       M.
           UNSTRING S DELIMITED BY "*"
               INTO R1 R2 TALLYING IN K.
           STOP RUN.
