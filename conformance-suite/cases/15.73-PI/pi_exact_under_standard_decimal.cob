      *>--- conformance-case
      *> id: pi_exact_under_standard_decimal
      *> rules: [RV-15.73.3-3, 2014-RV-15.68.2-4]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:15.68.2 RV4: "If standard-decimal arithmetic is in
      *> effect, the returned value is exactly
      *> 3.141592653589793238462643383279503."
      *>
      *> The value has 34 digits, all that a standard-decimal
      *> intermediate data item holds, and a literal has at most 31.
      *> Subtracting the first 31 digits leaves exactly
      *> 0.000000000000000000000000000000503, which times 10 ** 33 is
      *> the integer 503: the program shows it through an edited item.
      *> A value of another precision, or one computed in native
      *> arithmetic, leaves another number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E27.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FIRST-31 PIC 9V9(30)
           VALUE 3.141592653589793238462643383279.
       01  REST PIC S9(9)V9(3).
       01  REST-E PIC -(9)9.9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE REST = (FUNCTION PI - FIRST-31) * 10 ** 33
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-COMPUTE.
           MOVE REST TO REST-E.
           DISPLAY "DIGITS 32 TO 34" REST-E.
           STOP RUN.
