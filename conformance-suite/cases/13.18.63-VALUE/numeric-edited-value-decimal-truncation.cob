      *>--- conformance-case
      *> id: numeric-edited-value-decimal-truncation
      *> rules: [SR-13.18.63.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: numeric-edited-value-literal-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR6: "literals in formats 1, 2, and 4 of the
      *> VALUE clause may be numeric when they shall be converted to
      *> their numeric-edited forms according to the rules for the MOVE
      *> statement, such that no truncation of digits or sign is
      *> required". 123.456 has three decimal digits, the item two.
      *> Fails if the program is accepted with no diagnostic at the
      *> marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALEDD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 NE1 PIC ZZ9.99 VALUE 123.456.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY NE1.
           STOP RUN.
