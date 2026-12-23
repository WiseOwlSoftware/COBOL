      *>--- conformance-case
      *> id: pb8148_blank_line_in_literal
      *> rules: [SR-6.3.5-2, 2002-SR-6.2.5-p1, 2014-SR-6.3.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.3.6 (§2002:6.2.5; §2014:6.3.5; §1985:IV.7.2.3 in the
      *> same sense): "A blank line is one that contains only space
      *> characters between margin C and margin R". Such a line between
      *> the parts of a literal is passed over, for the fixed indicator
      *> and for the floating one. The second literal runs to margin R,
      *> so the last position of its line is part of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8148B.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "ABC"-
       
               "DEF".
           DISPLAY "ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJAB
       
      -    "END".
           STOP RUN.
