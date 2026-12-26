      *>--- conformance-case
      *> id: underflow_in_statements_other_than_compute
      *> rules: [GR-14.7.5-4, 2014-GR-14.7.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.7.5: the size error condition exists "if the nonzero
      *> result of an arithmetic statement after radix point alignment
      *> and any applicable rounding specifications is nearer to zero
      *> than permitted for the associated resultant data item" (case
      *> 4); §2014:14.7.4 has the case for a floating-point
      *> numeric-edited item, which E is. The exponent of E has one
      *> digit, so no nonzero magnitude below 0.01E-9, which is
      *> 1.0E-11, fits, whatever the first digit is.
      *> The results are -1.0E-12 (MULTIPLY and DIVIDE), 7.0E-13 (ADD)
      *> and -1.0E-13 (SUBTRACT): each is a size error and E keeps its
      *> 1. The last MULTIPLY gives -1.0E-8, which fits.
      *> Fails if only COMPUTE looks at the lower bound of the
      *> resultant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC +9.99E+9.
       01 A PIC S9V9(5) VALUE -0.00001.
       01 C PIC SV9(13) VALUE 0.0000000000003.
       01 D PIC SV9(13) VALUE 0.0000000000004.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO E
           MULTIPLY A BY 0.0000001 GIVING E
               ON SIZE ERROR DISPLAY "MULTIPLY: SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "MULTIPLY: STORED " E
           END-MULTIPLY
           MOVE 1 TO E
           DIVIDE A BY 10000000 GIVING E
               ON SIZE ERROR DISPLAY "DIVIDE: SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "DIVIDE: STORED " E
           END-DIVIDE
           MOVE 1 TO E
           ADD C D GIVING E
               ON SIZE ERROR DISPLAY "ADD: SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "ADD: STORED " E
           END-ADD
           MOVE 1 TO E
           SUBTRACT D FROM C GIVING E
               ON SIZE ERROR DISPLAY "SUBTRACT: SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "SUBTRACT: STORED " E
           END-SUBTRACT
           MOVE 1 TO E
           MULTIPLY A BY 0.001 GIVING E
               ON SIZE ERROR DISPLAY "MULTIPLY: SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "MULTIPLY: STORED " E
           END-MULTIPLY
           STOP RUN.
