      *>--- conformance-case
      *> id: pb8237-unselected-define-division-by-zero
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. A compile-time
      *> arithmetic expression is written so that no division by zero
      *> occurs (§2023:7.3.6.2 SR1c; §2014:7.3.5.1 SR1c;
      *> §2002:7.2.5.1 SR1c). The divisor is the literal 0, whatever
      *> ZZ stands for. The DEFINE directive stands in the false path
      *> of an IF directive. It is the one violation; the control is
      *> pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237E.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>DEFINE VV AS ZZ / 0
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
