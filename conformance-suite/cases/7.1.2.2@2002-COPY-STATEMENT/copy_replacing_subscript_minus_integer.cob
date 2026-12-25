      *>--- conformance-case
      *> id: copy_replacing_subscript_minus_integer
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> accept: [2002, 2014]
      *> files: [CPYSUBM.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9): "If subscripting is
      *> specified, it shall not include any arithmetic expressions as
      *> subscripts with the exception of a single literal or
      *> identifier, or an identifier plus or minus an integer".
      *> Text-1 is T(I - 1), an identifier minus an integer. It is
      *> allowed and matches the library text, which displays T(I - 1)
      *> and T(J); text-2 is T(3), so with J 2 the program displays cb.
      *> Unreplaced, T(I - 1) would display a.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYSUBMI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYSUBM REPLACING T(I - 1) BY T(3).
           STOP RUN.
