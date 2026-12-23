      *>--- conformance-case
      *> id: pb8237-unselected-if-exponentiation
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. "The exponentiation
      *> operator shall not be specified." (§2023:7.3.6.2 SR1a;
      *> §2014:7.3.5.1 SR1a; §2002:7.2.5.1 SR1a) The IF directive
      *> stands in a WHEN phrase that is not selected; what ZZ stands
      *> for does not matter to the rule. It is the one violation;
      *> the control is pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237D.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>EVALUATE 1
       >>WHEN 2
       >>IF ZZ + 2 ** 2 = 5
       >>END-IF
       >>END-EVALUATE
           DISPLAY "OK".
           STOP RUN.
