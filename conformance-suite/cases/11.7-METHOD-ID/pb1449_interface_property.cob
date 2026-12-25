*>--- conformance-case
*> id: pb1449_interface_property
*> rules: [GR-11.7.4-6, GR-11.7.4-7, FMT-8.4.3.9.2, FMT-11.7.2, 2002-FMT-8.4.2.9.1, 2002-FMT-11.6.1,
*>    2014-GR-11.7.3-6, 2014-GR-9.3.6-p1, 2014-FMT-8.4.2.9.1, 2002-FMT-10.5.1,
*>    2002-GR-9.3.5-p1, 2002-GR-11.6.3-6]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> kb/Work PB1449 -- a property reached through an INTERFACE-typed
      *> object reference.  ISO 11.7.2: the METHOD-ID format, with its
      *> {GET|SET} PROPERTY property-name-1 arm, is shared by method
      *> definitions and prototypes; 11.7.4 GR6/GR7: "If the GET phrase is
      *> specified, this method is a get property method for
      *> property-name-1" (SET likewise).  8.4.3.9.3 SR3: "a get property
      *> method shall exist for property-name-1 in the object referenced
      *> by identifier-1" -- here an object whose class implements the
      *> interface, PB1449A through a PROPERTY clause (13.18.42.4 GR1/GR2)
      *> and PB1449B through explicit GET/SET PROPERTY methods.
      *> Expected values (8.4.3.9.4 GR1 sending: the GET runs; GR2
      *> receiving: the SET runs):
      *>   A=00100  BAL OF I, I holding a PB1449A: the implicit GET, VALUE 100
      *>   A=00042  after MOVE 42 TO BAL OF I: the implicit SET stored 42
      *>   B=00007  BAL OF I, I holding a PB1449B: the explicit GET, W-BAL+1
      *>            with W-BAL VALUE 6
      *>   B=00021  after MOVE 10 TO BAL OF I: the explicit SET stores
      *>            2*10 = 20, and the explicit GET returns 20+1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1449P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1449A
           CLASS PB1449B
           INTERFACE PB1449I
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1449A.
       01 B USAGE OBJECT REFERENCE PB1449B.
       01 I USAGE OBJECT REFERENCE PB1449I.
       01  BAL-E1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1449A "NEW" RETURNING A.
           INVOKE PB1449B "NEW" RETURNING B.
           SET I TO A.
           MOVE BAL OF I TO BAL-E1
           DISPLAY "A=" BAL-E1.
           MOVE 42 TO BAL OF I.
           MOVE BAL OF I TO BAL-E1
           DISPLAY "A=" BAL-E1.
           SET I TO B.
           MOVE BAL OF I TO BAL-E1
           DISPLAY "B=" BAL-E1.
           MOVE 10 TO BAL OF I.
           MOVE BAL OF I TO BAL-E1
           DISPLAY "B=" BAL-E1.
           STOP RUN.
       END PROGRAM PB1449P.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1449I.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       END METHOD.
       END INTERFACE PB1449I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1449A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1449I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB1449I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1449A.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1449B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1449I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB1449I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5) VALUE 6.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           ADD 1 TO W-BAL GIVING LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           MULTIPLY 2 BY LK-V GIVING W-BAL.
       END METHOD.
       END OBJECT.
       END CLASS PB1449B.
