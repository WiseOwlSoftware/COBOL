*>--- conformance-case
*> id: pb7999_parenthesized_factor_after_scalar
*> rules: [SR-8.4.3.2.3-8, SR-8.4.2.3.3-2, 2002-SR-8.4.2.2.2-6, 2002-SR-8.4.1.2.2-2,
*>    2014-SR-8.4.2.2.2-8, 2014-SR-8.4.1.2.2-2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> A and B are no tables, so by §2023:8.4.2.3.3 SR2 no subscript can follow A; the "(" begins the next argument, and by §2023:8.8.1.2
      *> GR5 an arithmetic expression may begin with "(". Arguments: 4 and (3 - 1) * 2 = 4, sum 8; 4 and (3) * 2 = 6, sum 10;
      *> MAX of 4 and (3 - 1) * 3 = 6 is 6. The comma form writes the same list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGFACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 4.
       01 B PIC S9 VALUE 3.
       01 R PIC 99.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SUM (A, (B - 1) * 2)
           DISPLAY R
           COMPUTE R = FUNCTION SUM (A (B - 1) * 2)
           DISPLAY R
           COMPUTE R = FUNCTION SUM (A (B) * 2)
           DISPLAY R
           COMPUTE R = FUNCTION MAX (A (B - 1) * 3)
           DISPLAY R
           STOP RUN.
