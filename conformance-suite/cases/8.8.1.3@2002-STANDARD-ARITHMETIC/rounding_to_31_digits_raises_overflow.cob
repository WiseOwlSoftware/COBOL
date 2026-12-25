      *>--- conformance-case
      *> id: rounding_to_31_digits_raises_overflow
      *> rules: [2002-GR-8.8.1.3.1.3-3, 2014-GR-8.8.1.3.1.3.1-3,
      *>    2002-GR-14.6.4-5]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.3 item 3 and §2014:8.8.1.3.1.3.1 item 3 (the
      *> mode a program without the INTERMEDIATE ROUNDING clause has,
      *> §2014:11.9.9): a standard intermediate data item
      *> moved to a resultant-identifier without the ROUNDED phrase is
      *> rounded to 31 digits, and "Rounding of a standard intermediate
      *> data item may cause the size error condition to be raised or the
      *> EC-SIZE-OVERFLOW exception condition to exist."
      *> N is 31 nines and T is 10 ** 27, so the two factors after the
      *> first are 10 ** 945 and 10 ** 23. With N * 10 + 9 the product is
      *> 32 nines times 10 ** 968, the greatest value of a standard
      *> intermediate data item (§2002:8.8.1.3.1.1). In 31 digits it is
      *> 10 ** 1000, which is outside of the range: EC-SIZE-OVERFLOW.
      *> With N * 10 the last of the 32 digits is zero and the rounding
      *> changes nothing. That value is only too large for R:
      *> EC-SIZE-TRUNCATION (§2002:14.6.4). A compiler that does not
      *> round prints it twice. The size error condition exists by the
      *> rule of the expression alone (§2002:14.6.4 GR5: "if the rules
      *> for a statement or an expression explicitly specify that an
      *> EC-SIZE exception condition is set to exist"): the rounding is
      *> no arithmetic operation of GR4, and GR3 names the truncation.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDOVF.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(31) VALUE 9999999999999999999999999999999.
       01 T PIC 9(28) VALUE 1000000000000000000000000000.
       01 R PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       M-P.
           COMPUTE R = (N * 10 + 9)
               * ((((T ** 4) ** 4) ** 2) * (T ** 3))
               * 100000000000000000000000
               ON SIZE ERROR
                   DISPLAY FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           COMPUTE R = (N * 10)
               * ((((T ** 4) ** 4) ** 2) * (T ** 3))
               * 100000000000000000000000
               ON SIZE ERROR
                   DISPLAY FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           STOP RUN.
