*>--- conformance-case
*> id: pb451-self-sender-factory-method-instance-receiver-control
*> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
*>    2002-GR-13.16.58.3-14, 2014-GR-13.18.60.3-21, GR-13.18.60.4-22]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb451-self-sender-factory-method-instance-receiver: the same
*> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N5K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N5CK.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N5CK "MK".
           STOP RUN.
       END PROGRAM PB451N5K.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N5CK.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG".
       END METHOD TAG.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF PB451N5CK.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD MK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO".
       END METHOD WHO.
       END OBJECT.
       END CLASS PB451N5CK.
