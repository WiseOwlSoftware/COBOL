*>--- conformance-case
*> id: pb1551-self-receiving-control
*> rules: [SR-8.4.3.8.3-2, 2002-SR-8.4.2.8.2-2,
*>    2014-SR-8.4.2.8.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1551-self-receiving:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551SM-C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1551SM-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551SC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           SET O TO SELF
            SET O TO SELF.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1551SC.
