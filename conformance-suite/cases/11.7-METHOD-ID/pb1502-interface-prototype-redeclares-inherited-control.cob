*>--- conformance-case
*> id: pb1502-interface-prototype-redeclares-inherited-control
*> rules: [SR-11.7.3-4, SR-8.4.6.5-p3, 2014-SR-11.7.2-4]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1502-interface-prototype-redeclares-inherited:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N2K.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N2K.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. MQ5IK.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE MQ5IK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. MQ5JK INHERITS FROM MQ5IK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE MQ5IK.
       PROCEDURE DIVISION.
       END INTERFACE MQ5JK.
