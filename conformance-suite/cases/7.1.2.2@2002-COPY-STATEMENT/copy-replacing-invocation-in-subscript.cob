      *>--- conformance-case
      *> id: copy-replacing-invocation-in-subscript
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: copy-replacing-invocation-in-subscript-control
      *> files: [CPYIDFMT.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9): "The format of any
      *> identifier specified in subscripts, reference modifiers, or
      *> function arguments shall be" one of the formats it lists. The
      *> identifier in a subscript of text-1 is an inline method
      *> invocation, which is none of them. Text-1 is archaic, so the
      *> control marks its own COPY statement.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that looks at the identifiers in function arguments
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPINVSUF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 S PIC X(5) VALUE "abcde".
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYIDFMT REPLACING T (O :: "M")
               BY T (1).
           STOP RUN.
