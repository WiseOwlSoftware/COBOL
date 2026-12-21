      *>--- conformance-case
      *> id: pb7653-folded-numeric-function-integer-arg-flagged
      *> rules: [2002-SR-8.4.2.2.2-9]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb7653-folded-numeric-function-integer-arg-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.2 SR9: "A numeric function shall not be
      *> specified where an integer operand is required, even though a
      *> particular reference of the numeric function might yield an
      *> integer value." §2002:15.33 Table 1 row 1 makes
      *> HIGHEST-ALGEBRAIC of an argument of type alphanumeric (the
      *> numeric-edited item E) a numeric function, and §2002:15.31.2
      *> AR1 requires FACTORIAL's argument-1 to be an integer. The line
      *> whose sequence number area reads << is the one violation: its
      *> value is the integer 9 (the greatest value PIC Z9 represents),
      *> and the rule refuses it whatever the value. A compiler that
      *> judges the value it can compute at translation accepts it and
      *> fails. The control is the same program over the integer item I
      *> (§2002:15.33 Table 1 row 2, an integer function).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7653F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC Z9.
       01 R PIC 9(6).
       01 D PIC X(6).
       PROCEDURE DIVISION.
           COMPUTE R =
<<           FUNCTION FACTORIAL (FUNCTION HIGHEST-ALGEBRAIC (E))
           MOVE R TO D
           DISPLAY D
           STOP RUN.
