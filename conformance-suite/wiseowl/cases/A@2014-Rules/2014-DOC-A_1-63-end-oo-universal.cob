      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-oo-universal
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-OO-UNIVERSAL  the returning item is PIC 9(4), the receiver
      *>     PIC 9(6). The method is not executed.
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D14A163LC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 W PIC 9(6) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE D14A163LC "New" RETURNING U
           DISPLAY "BEFORE"
           INVOKE U "TAKE" RETURNING W
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM D14A163L.
       IDENTIFICATION DIVISION.
       CLASS-ID. D14A163LC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9(4).
       PROCEDURE DIVISION RETURNING LK.
       MAIN-P.
           DISPLAY "METHOD RAN"
           MOVE 1 TO LK.
       END METHOD TAKE.
       END OBJECT.
       END CLASS D14A163LC.
