*>--- conformance-case
*> id: pb303_as_interface_id_zero_length-control
*> rules: [2014-SR-11.6.2-1, SR-11.6.3-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb303_as_interface_id_zero_length:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB303IZK AS "PB303IZX".
       PROCEDURE DIVISION.
       END INTERFACE PB303IZK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB303IZMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB303IZMK.
