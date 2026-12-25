*>--- conformance-case
*> id: pb303_as_interface_id_literal-control
*> rules: [SR-11.6.3-1, FMT-11.6.2, 2014-SR-11.6.2-1, 2002-SR-11.5.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb303_as_interface_id_literal:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB303IQK AS "PB303IQX".
       PROCEDURE DIVISION.
       END INTERFACE PB303IQK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB303IQMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB303IQMK.
