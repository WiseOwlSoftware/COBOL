      *>--- conformance-case
      *> id: perform-varying-index-by-floating-literal
      *> rules: [SR-5.5-2, 2014-SR-5.5-2, 2002-SR-5.4-2, SR-14.9.28.3-4,
      *>    2014-SR-14.9.27.2-5, 2002-SR-14.8.27.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform_varying_index_by_integer
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR2 a): where a syntax rule says integer and the
      *> operand is a literal, "it shall be an integer literal, as
      *> defined in 8.3.3.3.2, Fixed-point numeric literals".
      *> §2023:14.9.28.3 SR4 says it of the BY phrase that goes with an
      *> index-name: "The literal in the associated BY phrase shall be a
      *> nonzero integer." 2.0E0 is a floating-point literal; its value,
      *> 2, is a whole number.
      *> Fails if the marked line is accepted because of its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVIXFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "." TO T.
<<         PERFORM MARK-IT VARYING IX FROM 1 BY 2.0E0
               UNTIL IX > 6.
           DISPLAY T.
           STOP RUN.
       MARK-IT.
           MOVE "X" TO E (IX).
