*>--- conformance-case
*> id: pb303_as_class_id_literal-control
*> rules: [SR-11.3.3-1, FMT-11.3.2, 2014-SR-11.3.2-1, 2002-SR-11.2.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb303_as_class_id_literal:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB303CQK AS "PB303CQX".
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB303CQK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB303CQMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB303CQMK.
