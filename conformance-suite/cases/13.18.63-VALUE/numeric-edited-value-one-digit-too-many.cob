      *>--- conformance-case
      *> id: numeric-edited-value-one-digit-too-many
      *> rules: [SR-13.18.63.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: numeric-edited-value-literal-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR6: numeric literals "shall be converted to
      *> their numeric-edited forms according to the rules for the MOVE
      *> statement, such that no truncation of digits or sign is
      *> required". 1000 has four integer digits, the item three: the
      *> smallest integer that does not fit. Fails if a compiler allows
      *> one digit too many.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALEDK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 NE1 PIC ZZ9.99 VALUE 1000.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY NE1.
           STOP RUN.
