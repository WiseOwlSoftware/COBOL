      *>--- conformance-case
      *> id: rounding_to_31_digits_raises_overflow_truncation
      *> rules: [2014-GR-8.8.1.3.1.3.4-3]
      *> accept: [2014]
      *> requires: [A.3-10, A.3-46, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.4 item 3: a standard intermediate data item
      *> moved to a resultant-identifier without the ROUNDED phrase is
      *> rounded to 31 digits, and "Rounding of a standard intermediate
      *> data item may cause the size error condition to be raised or the
      *> EC-SIZE-OVERFLOW exception condition to exist."
      *> Under INTERMEDIATE ROUNDING IS TRUNCATION "the rounding shall
      *> occur as described for the ROUNDED phrase"
      *> (§2014:8.8.1.3.1.3.4): to the nearest value, so 32 nines go up.
      *> N is 31 nines and T is 10 ** 27, so the two factors after the
      *> first are 10 ** 945 and 10 ** 23. With N * 10 + 9 the product is
      *> 32 nines times 10 ** 968, the greatest value of a standard
      *> intermediate data item (§2014:8.8.1.3.1.1). In 31 digits it is
      *> 10 ** 1000, which is outside of the range: EC-SIZE-OVERFLOW.
      *> With N * 10 the last of the 32 digits is zero and the rounding
      *> changes nothing. That value is only too large for R:
      *> EC-SIZE-TRUNCATION (§2014:14.7.4). A compiler that does not
      *> look at the range after the rounding prints it twice.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDOVFT.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS TRUNCATION.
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
