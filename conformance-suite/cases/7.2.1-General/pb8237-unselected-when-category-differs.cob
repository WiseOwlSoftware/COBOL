      *>--- conformance-case
      *> id: pb8237-unselected-when-category-differs
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. "All operands of one
      *> EVALUATE directive shall be of the same category."
      *> (§2023:7.3.13.3 SR11; §2014:7.3.10.2 SR11; §2002:7.2.10.2
      *> SR11) The first selection object is numeric and the second
      *> alphanumeric, whatever ZZ stands for. The EVALUATE directive
      *> stands in the false path of an IF directive. It is the one
      *> violation; the control is
      *> pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237J.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>EVALUATE ZZ
       >>WHEN 1
       >>WHEN "A"
       >>END-EVALUATE
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
