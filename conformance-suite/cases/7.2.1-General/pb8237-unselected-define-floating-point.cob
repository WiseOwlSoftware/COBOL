      *>--- conformance-case
      *> id: pb8237-unselected-define-floating-point
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. "A literal in a
      *> compiler directive shall not be specified as a concatenation
      *> expression, a figurative constant, or a floating-point
      *> numeric literal." (§2023:7.3.3 SR10; §2014:7.3.2 SR10;
      *> §2002:7.2.2 SR10) The DEFINE directive stands in the false
      *> path of an IF directive. It is the one violation; the
      *> control is pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237C.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>DEFINE VV AS 1.5E1
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
