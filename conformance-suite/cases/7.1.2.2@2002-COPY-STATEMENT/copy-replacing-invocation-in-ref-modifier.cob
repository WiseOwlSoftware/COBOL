      *>--- conformance-case
      *> id: copy-replacing-invocation-in-ref-modifier
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: copy-replacing-invocation-in-ref-modifier-control
      *> files: [CPYIDFMT.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9): "The format of any
      *> identifier specified in subscripts, reference modifiers, or
      *> function arguments shall be" one of the formats it lists. The
      *> identifier in a reference modifier of text-1 is an inline
      *> method invocation, which is none of them. Text-1 is archaic, so
      *> the control marks its own COPY statement.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that looks at the identifiers in function arguments
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPINVRMF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 S PIC X(5) VALUE "abcde".
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYIDFMT REPLACING S (O :: "M" : 1)
               BY S (1 : 1).
           STOP RUN.
