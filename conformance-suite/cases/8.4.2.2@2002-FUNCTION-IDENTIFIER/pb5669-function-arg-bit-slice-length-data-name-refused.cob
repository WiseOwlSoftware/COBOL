      *>--- conformance-case
      *> id: pb5669-function-arg-bit-slice-length-data-name-refused
      *> rules: [2002-SR-8.4.2.2.2-12, 2014-SR-8.4.2.2.2-14]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb5669-function-arg-bit-slice-length-literal-control
      *> source-format: fixed
      *>---
      *> kb/Work PB5669 - §2002:8.4.2.2.2 SR12 a) and §2014:8.4.2.2.2 SR14 a): "subscripting and reference modification in
      *>   argument-1 consist of only fixed-point numeric literals or arithmetic expressions in which all operands are
      *>   fixed-point numeric literals and the exponentiation operator is not specified". The length L of B16 (9:L) is a
      *>   data-name and no other rule is broken, so the program is refused at 2002 and 2014 (COBOL2471); the 2023 rule, which
      *>   restricts the leftmost position alone, accepts it: pb5669_function_arg_bit_slice_length_data_name.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N5669GF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-G PIC 1 USAGE BIT ANY LENGTH.
       01 L-R PIC 1(8).
       PROCEDURE DIVISION USING BY REFERENCE L-G RETURNING L-R.
           MOVE L-G TO L-R
           GOBACK.
       END FUNCTION N5669GF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5669GM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N5669GF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B16 PIC 1(16) USAGE BIT VALUE B"1111000010100011".
       01 WR PIC 1(8).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION N5669GF (B16 (9:L)) TO WR
           IF WR = B"10100011"
              DISPLAY "R=SECOND BYTE"
           ELSE
              DISPLAY "R=OTHER"
           END-IF
           STOP RUN.
       END PROGRAM N5669GM.
