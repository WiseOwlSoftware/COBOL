*>--- conformance-case
*> id: pb303_as_method_id_literal-control
*> rules: [SR-11.7.3-1, 2014-SR-11.7.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb303_as_method_id_literal:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB303MQK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PB303MQM AS "PB303MQMX".
       PROCEDURE DIVISION.
       MQ-P.
           GOBACK.
       END METHOD PB303MQM.
       END OBJECT.
       END CLASS PB303MQK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB303MQNK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB303MQNK.
