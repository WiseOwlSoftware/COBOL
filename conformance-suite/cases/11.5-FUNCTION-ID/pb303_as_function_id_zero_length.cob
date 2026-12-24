*>--- conformance-case
*> id: pb303_as_function_id_zero_length
*> rules: [2014-SR-11.5.2-1, SR-11.5.3-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb303_as_function_id_zero_length-control
*> source-format: free
*>---
*> The AS literal of FUNCTION-ID is a zero-length literal.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB303FZ AS "". *> <<
       DATA DIVISION.
       LINKAGE SECTION.
       01  FN-R PIC 9(4).
       PROCEDURE DIVISION RETURNING FN-R.
       FN-P.
           MOVE 1 TO FN-R.
           GOBACK.
       END FUNCTION PB303FZ.
