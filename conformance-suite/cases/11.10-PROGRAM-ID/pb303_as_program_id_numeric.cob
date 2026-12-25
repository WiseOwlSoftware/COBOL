*>--- conformance-case
*> id: pb303_as_program_id_numeric
*> rules: [2002-SR-11.9.2-1, 2014-SR-11.10.2-1, SR-11.10.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb303_as_program_id_numeric-control
*> source-format: free
*>---
*> The AS literal of PROGRAM-ID is a numeric literal, neither
*> alphanumeric nor national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303NUM AS 12. *> <<
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
