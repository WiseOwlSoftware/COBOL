      *>--- conformance-case
      *> id: suite14_quotation_hyphen_of_other_symbol
      *> rules: [GR-6.2.3.1-T1.3, 2014-GR-6.2.2-T1.3,
      *>    2002-GR-6.1.2-T1.3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:6.2.2 Table 1 row 3: "literal with the same quotation
      *> symbol in its opening delimiter"
      *> A quotation symbol and a hyphen inside a literal that the other
      *> quotation symbol opens are characters of the literal, not a
      *> continuation indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1UTPAIJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE 'a"-b'.
       01 B PIC X(5) VALUE "c'-d".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
           DISPLAY B
           STOP RUN.
