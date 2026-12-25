*>--- conformance-case
*> id: pb303_as_function_id_zero_length-control
*> rules: [2014-SR-11.5.2-1, SR-11.5.3-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb303_as_function_id_zero_length:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB303FZK AS "PB303FZX".
       DATA DIVISION.
       LINKAGE SECTION.
       01  FN-R PIC 9(4).
       PROCEDURE DIVISION RETURNING FN-R.
       FN-P.
           MOVE 1 TO FN-R.
           GOBACK.
       END FUNCTION PB303FZK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB303FZMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB303FZMK.
