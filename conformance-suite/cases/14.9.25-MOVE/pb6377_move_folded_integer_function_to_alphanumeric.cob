*>--- conformance-case
*> id: pb6377_move_folded_integer_function_to_alphanumeric
*> rules: [SR-14.9.25.3-10, GR-15.2-5, 2014-RV-15.6-T22.33]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> kb/Work PB6377. ISO 15.43.1: "The type of this function depends upon the argument types as follows" - an
      *> Integer argument makes HIGHEST-ALGEBRAIC an INTEGER function (cite.py OK). An integer function has "no digits
      *> to the right of the decimal point" (15.2 GR5), so it is the Integer row of 14.9.25.3 SR10 Table 16, which moves
      *> to an alphanumeric receiver. HIGHEST-ALGEBRAIC of PIC 999 is 999 (15.43.4 RV2), the value the compiler knows
      *> at compile time. How many digits the returned item has is the implementor's under native arithmetic (15.4.1), so
      *> the receiver holds 40 characters and the test reads back the value of the digits moved: 999.
      *> Fails if the folded value and the unfolded call take different Table 16 rows (the row is the function's
      *> type, never the form of its value), here by refusing the integer function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6377I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 I PIC 999.
       77 X PIC X(40).
       77 V PIC 9(4).
       77 V-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (I) TO X
           COMPUTE V = FUNCTION NUMVAL (X)
           MOVE V TO V-E
           DISPLAY V-E
           STOP RUN.
