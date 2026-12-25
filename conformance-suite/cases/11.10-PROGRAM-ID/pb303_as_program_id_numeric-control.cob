*>--- conformance-case
*> id: pb303_as_program_id_numeric-control
*> rules: [2002-SR-11.9.2-1, 2014-SR-11.10.2-1, SR-11.10.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb303_as_program_id_numeric:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303NUMK AS "PB303NUMX".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
