*>--- conformance-case
*> id: pb1142-divide-into-inline-receiver-control
*> rules: [2002-SR-8.4.2.4.2-1, 2014-SR-8.4.2.4.2-1,
*>    SR-8.4.3.4.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1142-divide-into-inline-receiver:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1142N1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1142N1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3)V9 VALUE 2.5.
       01 Q PIC 9(3)V9 VALUE 0.
       01 OB USAGE OBJECT REFERENCE PB1142N1C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1142N1C "NEW" RETURNING OB.
           DIVIDE A INTO OB :: "GETX" GIVING Q
           IF Q = 1.6
               DISPLAY "Q IS 1.6"
           ELSE
               DISPLAY "Q IS NOT 1.6"
           END-IF. 
           STOP RUN.
       END PROGRAM PB1142N1-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1142N1C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC 9(3)V9.
       PROCEDURE DIVISION RETURNING LK-X.
       MAIN.
           MOVE 4 TO LK-X.
       END METHOD GETX.
       END OBJECT.
       END CLASS PB1142N1C.
