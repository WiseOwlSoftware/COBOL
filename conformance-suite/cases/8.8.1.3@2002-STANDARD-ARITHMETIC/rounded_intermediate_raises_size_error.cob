      *>--- conformance-case
      *> id: rounded_intermediate_raises_size_error
      *> rules: [2002-GR-8.8.1.3.1.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.3 item 3: a standard intermediate data item
      *> moved to a resultant-identifier without the ROUNDED phrase
      *> is rounded to 31 digits, and "Rounding of a standard
      *> intermediate data item may cause the size error condition to
      *> be raised".
      *> 1 / K is 32 threes and times K 32 nines after the point. In
      *> 31 digits that is 1, which PIC V9(5) cannot hold: the size
      *> error condition exists and R is unchanged. Without the
      *> rounding R would be .99999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDSIZ.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 R PIC V9(5) VALUE .12345.
       01 R-X REDEFINES R PIC X(5).
       PROCEDURE DIVISION.
       M-P.
           COMPUTE R = 1 / K * K
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           DISPLAY R-X
           STOP RUN.
