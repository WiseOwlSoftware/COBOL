      *>--- conformance-case
      *> id: pb8236-unselected-define-boolean-below-2023
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. The operand of a
      *> DEFINE directive is an arithmetic expression, a literal or
      *> PARAMETER (§2002:7.2.9.1; §2014:7.3.9.1); a boolean
      *> expression is one from 2023 (§2023:7.3.11.2). The DEFINE
      *> directive stands in the false path of an IF directive. It is
      *> the one violation; the control is
      *> pb8236_unselected_operands_of_each_edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236F.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>DEFINE VV AS B"01" B-AND B"11"
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
