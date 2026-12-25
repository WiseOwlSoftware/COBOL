      *>--- conformance-case
      *> id: pb1359-floating-on-fixed-continuation-control
      *> rules: [SR-6.2.3.2-5, 2014-SR-6.2.2.1-5, 2002-SR-6.1.2.1-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR5: the marked line has the fixed continuation
      *> indicator alone. The first literal has 54 characters: AB, 50
      *> spaces up to margin R, CD.
      *> The control of pb1359-floating-on-fixed-continuation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "AB                                                  
<<    -    "CD" "EFGH".
           STOP RUN.
