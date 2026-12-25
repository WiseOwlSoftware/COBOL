      *>--- conformance-case
      *> id: copy-replacing-later-subscript-arithmetic
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: copy-replacing-later-subscript-arithmetic-control
      *> files: [CPYSUB2D.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9) - "it shall not include
      *> any arithmetic expressions as subscripts with the exception of a
      *> single literal or identifier, or an identifier plus or minus an
      *> integer": the second subscript of text-1 is the expression
      *> I * 2; the first complies.
      *> Text-1 is archaic, so the control marks its own COPY statement.
      *> Fails if the first subscript alone is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYSUB2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "abcd".
          05 R OCCURS 2.
             10 T PIC X OCCURS 2.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYSUB2D REPLACING T(I, I * 2) BY T(2, 2).
           STOP RUN.
