      *>--- conformance-case
      *> id: g2002-hex-boolean-literal-164-positions
      *> rules: [2002-SR-8.3.1.2.3.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-hex-boolean-literal-160-positions
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.3.2 SR1, under ALL FORMATS: "The length of a
      *> boolean literal, excluding the separators that delimit the
      *> literal, shall be greater than zero and less than or equal to
      *> 160 boolean character positions." A hexadecimal digit stands
      *> for four of them (§2002:8.3.1.2.3.3 GR4).
      *> The marked statement has a literal of 41 digits, 164
      *> positions; its control has 40 digits.
      *> Fails if the digits of the source text are counted, or if the
      *> upper limit is kept for format 1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BOL04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(164).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE BX"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF"
               TO B1
           IF B1 (160:1) = B"1" AND B1 (161:1) = B"0"
               DISPLAY "160 POSITIONS"
           END-IF
           STOP RUN.
