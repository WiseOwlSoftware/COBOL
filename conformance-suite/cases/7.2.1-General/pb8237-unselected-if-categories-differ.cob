      *>--- conformance-case
      *> id: pb8237-unselected-if-categories-differ
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. "The operands shall
      *> be of the same category." (§2023:7.3.8.2 SR1a.1;
      *> §2014:7.3.7.1 SR1a.1; §2002:7.2.7.1 SR1a.1) One operand is a
      *> numeric literal and the other an alphanumeric one. The IF
      *> directive stands in the false path of another. It is the one
      *> violation; the control is
      *> pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237F.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF 1 = "A"
       >>END-IF
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
