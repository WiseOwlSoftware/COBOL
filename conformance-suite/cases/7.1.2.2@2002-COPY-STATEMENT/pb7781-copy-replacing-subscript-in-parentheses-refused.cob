      *>--- conformance-case
      *> id: pb7781-copy-replacing-subscript-in-parentheses-refused
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> files: [PB7781L.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9, the same words) -
      *> "If subscripting is specified, it shall not include any
      *> arithmetic expressions as subscripts with the exception of a
      *> single literal or identifier, or an identifier plus or minus
      *> an integer". The subscript of text-1 is an arithmetic
      *> expression in parentheses (kb/Work PB7781).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB7781L REPLACING
             T ((I * 2))
             BY T (3).
           STOP RUN.
