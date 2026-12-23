      *>--- conformance-case
      *> id: pb8235-nested-unknown-directive
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives and floating indicators among
      *> them. WIBBLE is no compiler-directive word (§2023:8.12;
      *> §2014:8.12; §2002:8.12), so the line is no directive. It
      *> stands in a branch whose own condition is true, inside a
      *> branch that is left out. It is the one violation; the
      *> control is pb8235_unselected_text_is_not_read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235F.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>EVALUATE 1
       >>WHEN 1
       >>IF 1 = 1
       >>WIBBLE
       >>END-IF
       >>END-EVALUATE
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
