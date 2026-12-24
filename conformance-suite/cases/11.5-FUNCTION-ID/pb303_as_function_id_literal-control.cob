*>--- conformance-case
*> id: pb303_as_function_id_literal-control
*> rules: [SR-11.5.3-1, 2014-SR-11.5.2-1, 2002-SR-11.4.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb303_as_function_id_literal:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB303FQK AS "PB303FQX".
       DATA DIVISION.
       LINKAGE SECTION.
       01  FN-R PIC 9(4).
       PROCEDURE DIVISION RETURNING FN-R.
       FN-P.
           MOVE 1 TO FN-R.
           GOBACK.
       END FUNCTION PB303FQK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB303FQMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB303FQMK.
