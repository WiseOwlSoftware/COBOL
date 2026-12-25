      *>--- conformance-case
      *> id: class-two-characters-after-through
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR17 b 4: "Each alphanumeric literal, when a
      *> THROUGH phrase is specified, shall be one character in length."
      *> The same sentence stands in §2014:12.3.6.2 and §2002:12.2.6.2.
      *> The literal after THRU has two characters, in the second
      *> operand of the clause. suite14-class-two-characters-through has
      *> the long literal before THRU. Fails if only the literal before
      *> THRU is measured, or only the first operand of the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSTHR2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CZ IS "X" "A" THRU "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
