      *>--- conformance-case
      *> id: pb8237-unselected-if-boolean-of-two
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. A boolean condition
      *> "shall reference only boolean items of length 1"
      *> (§2023:8.8.4.3.3 SR1; §2014:8.8.4.1.2.2 SR1;
      *> §2002:8.8.4.1.2.2 SR1). The condition is a boolean literal
      *> of two positions. The IF directive stands in the false path
      *> of another. It is the one violation; the control is
      *> pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237I.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF B"10"
       >>END-IF
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
