      *>--- conformance-case
      *> id: pb8237-unselected-if-operand-not-boolean
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. In a compile-time
      *> boolean expression "all operands shall be boolean literals
      *> or boolean expressions" (§2023:7.3.7.2 SR1; §2014:7.3.6.1
      *> SR1; §2002:7.2.6.1 SR1). The second operand of B-AND is
      *> alphanumeric. The IF directive stands in the false path of
      *> another. It is the one violation; the control is
      *> pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237H.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF B"1" B-AND "A" = B"1"
       >>END-IF
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
