*>--- conformance-case
*> id: pb303_as_in_contained_program-control
*> rules: [SR-11.10.3-2, 2014-SR-11.10.2-2, 2002-SR-11.9.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb303_as_in_contained_program:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303OUTK.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303INNK.
       PROCEDURE DIVISION.
       INNER-P.
           GOBACK.
       END PROGRAM PB303INNK.
       END PROGRAM PB303OUTK.
