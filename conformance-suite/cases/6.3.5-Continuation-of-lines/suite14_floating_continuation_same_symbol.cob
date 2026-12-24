      *>--- conformance-case
      *> id: suite14_floating_continuation_same_symbol
      *> rules: [SR-6.3.5-p4, 2014-GR-6.3.4-p5, 2002-GR-6.2.4-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:6.3.4 p5: "The first nonspace character in the
      *> program-text area of the continuation line shall be a quotation
      *> symbol matching the quotation symbol used in the opening
      *> delimiter."
      *> The continuation line of a literal that a floating indicator
      *> continues begins with the quotation symbol of the opening
      *> delimiter. The control of the case in which it is the other
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WWWKL1T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(6) VALUE "ABC"-
           "DEF".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
           STOP RUN.
