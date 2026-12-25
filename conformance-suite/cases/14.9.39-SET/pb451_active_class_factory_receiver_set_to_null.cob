*>--- conformance-case
*> id: pb451_active_class_factory_receiver_set_to_null
*> rules: [SR-14.9.39.3-14, 2014-SR-14.9.35.2-14,
*>    2002-SR-14.8.35.2-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The legal program of pb451-active-class-factory-receiver-in-instance-method.
*> §2023:14.9.39.3 SR14 c) (§2014:14.9.35.2 SR14 c),
*> §2002:14.8.35.2 SR14 c)): "the predefined object reference NULL" is a
*> sender for a receiver described with ACTIVE-CLASS, with FACTORY too and in any method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451P8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451P8C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB451P8C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451P8C "NEW" RETURNING O.
           INVOKE O "MK".
           STOP RUN.
       END PROGRAM PB451P8.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451P8C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO".
       END METHOD WHO.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO NULL.
           IF R = NULL
               DISPLAY "R IS NULL"
           END-IF.
       END METHOD MK.
       END OBJECT.
       END CLASS PB451P8C.
