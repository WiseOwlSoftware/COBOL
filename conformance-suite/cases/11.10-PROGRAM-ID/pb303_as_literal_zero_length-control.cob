*>--- conformance-case
*> id: pb303_as_literal_zero_length-control
*> rules: [SR-11.10.3-1, 2014-SR-11.10.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb303_as_literal_zero_length:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303ZROK AS "PB303ZROX".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
