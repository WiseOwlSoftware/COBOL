      *>--- conformance-case
      *> id: fixed_continuation_keeps_leading_spaces
      *> rules: [SR-6.3.5-p4, 2014-GR-6.3.4-p5, 2002-GR-6.2.4-p5,
      *>    GR-6.5-6, 2014-GR-6.5-6, 2002-GR-6.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 p4 (§2014:6.3.4 p5, §2002:6.2.4 p5): "The
      *> continuation starts with the character immediately after the
      *> quotation symbol in the continuation line." §2023:6.5 GR6 a)
      *> (§2014:6.5 GR6 a, §2002:6.4 GR7 a): of a literal, the content
      *> "beginning with the first character after the initial quotation
      *> symbol" is appended. The first nonspace character is where
      *> the content of any other string begins (GR6 b).
      *> The two literals open in one position of their lines, so they
      *> are equal up to margin R, wherever that margin stands. The
      *> continuation line of the second has two spaces after its
      *> quotation symbol, so the second literal is longer by 2.
      *> Fails if the spaces after the quotation symbol are skipped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTSPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1 PIC 9(4).
       01 L2 PIC 9(4).
       01 D PIC 9.
       01 D-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE L1 = FUNCTION LENGTH (
                                                         "AB            
      -    "CD").
           COMPUTE L2 = FUNCTION LENGTH (
                                                         "AB            
      -    "  CD").
           COMPUTE D = L2 - L1.
           MOVE D TO D-E.
           DISPLAY "LONGER BY " D-E.
           STOP RUN.
