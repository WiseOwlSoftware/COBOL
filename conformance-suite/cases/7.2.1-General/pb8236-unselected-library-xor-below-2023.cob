      *>--- conformance-case
      *> id: pb8236-unselected-library-xor-below-2023
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> files: [PB8236L.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. The logical operators
      *> are "the words AND, NOT, and OR" (§2002:8.7.6; §2014:8.7.6);
      *> XOR is one from 2023 (§2023:8.7.6), so below it the
      *> condition is no constant conditional expression. The IF
      *> directive stands in the false path of an IF directive of the
      *> library text that PB8236L holds. It is the one violation;
      *> the control is pb8236_unselected_operands_of_each_edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236I.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COPY PB8236L.
           DISPLAY "OK".
           STOP RUN.
