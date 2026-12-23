      *>--- conformance-case
      *> id: pb8236-unselected-evaluate-shift-below-2023
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. The boolean operators
      *> of 2002 and 2014 are B-AND, B-OR, B-XOR and B-NOT
      *> (§2002:8.7.2; §2014:8.7.2); B-SHIFT-L is one from 2023
      *> (§2023:8.7.2). The EVALUATE directive stands in the false
      *> path of an IF directive. It is the one violation; the
      *> control is pb8236_unselected_operands_of_each_edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236D.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>EVALUATE B"01" B-SHIFT-L 1
       >>WHEN B"10"
       >>END-EVALUATE
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
