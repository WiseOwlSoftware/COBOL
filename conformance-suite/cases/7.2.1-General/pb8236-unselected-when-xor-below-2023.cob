      *>--- conformance-case
      *> id: pb8236-unselected-when-xor-below-2023
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. The logical operators
      *> are "the words AND, NOT, and OR" (§2002:8.7.6; §2014:8.7.6);
      *> XOR is one from 2023 (§2023:8.7.6), so below it the
      *> condition is no constant conditional expression. The WHEN
      *> phrase stands in an ELSE phrase that is left out. It is the
      *> one violation; the control is
      *> pb8236_unselected_operands_of_each_edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236B.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 1
       >>ELSE
       >>EVALUATE TRUE
       >>WHEN 1 = 1 XOR 1 = 2
       >>END-EVALUATE
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
