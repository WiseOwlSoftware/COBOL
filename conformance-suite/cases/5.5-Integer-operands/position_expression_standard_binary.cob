      *>--- conformance-case
      *> id: position_expression_standard_binary
      *> rules: [GR-5.5-3, 2014-GR-5.5-3]
      *> accept: {from: 2014}
      *> requires: [A.3-2, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:5.5 GR3 b) (§2014:5.5 GR3 b): under any mode of standard
      *> arithmetic an integer operand "shall be equal to a standard
      *> intermediate data item ... whose decimal fixed-point
      *> representation contains only zeros to the right of the decimal
      *> point". The mode is STANDARD-BINARY; 0.5 is exact in it.
      *> IX * 0.5 + 1 is 2: an integer, so occurrence 2 is selected.
      *> IX + 0.5 is 2.5: §2023:8.4.2.3.4 GR1 b) sets
      *> EC-BOUND-SUBSCRIPT when the subscript "does not result in an
      *> integer".
      *> Fails if the fraction is dropped (B or C is displayed), or if
      *> an expression with a fraction in it is taken for no integer.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POSSTBIN.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB VALUE "ABC".
          05 T PIC X OCCURS 3.
       01 IX PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-SUB-P.
           DISPLAY "NO INTEGER".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY T (IX * 0.5 + 1).
           DISPLAY T (IX + 0.5).
           DISPLAY "END".
           STOP RUN.
