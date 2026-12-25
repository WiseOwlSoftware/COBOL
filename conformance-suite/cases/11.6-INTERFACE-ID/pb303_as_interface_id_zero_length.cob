*>--- conformance-case
*> id: pb303_as_interface_id_zero_length
*> rules: [2014-SR-11.6.2-1, SR-11.6.3-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb303_as_interface_id_zero_length-control
*> source-format: free
*>---
*> The AS literal of INTERFACE-ID is a zero-length literal.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB303IZ AS "". *> <<
       PROCEDURE DIVISION.
       END INTERFACE PB303IZ.
