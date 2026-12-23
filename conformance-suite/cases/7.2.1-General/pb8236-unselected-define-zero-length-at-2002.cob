      *>--- conformance-case
      *> id: pb8236-unselected-define-zero-length-at-2002
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. A literal of 2002 has
      *> one or more characters between its delimiters
      *> (§2002:8.3.1.2.1.1); the empty one is a literal from 2014
      *> (§2014:8.3.1.2.1.1). The DEFINE directive stands in the
      *> false path of an IF directive. It is the one violation; the
      *> control is pb8236_unselected_operands_of_each_edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236H.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>DEFINE VV AS ""
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
