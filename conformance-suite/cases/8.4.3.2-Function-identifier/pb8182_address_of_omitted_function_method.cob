      *>--- conformance-case
      *> id: pb8182_address_of_omitted_function_method
      *> rules: [GR-8.4.3.2.4-8, GR-14.9.23.4-10,
      *>    2014-GR-14.9.22.3-10, 2014-GR-8.4.2.2.3-8]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB8182 - ADDRESS OF a parameter whose argument was omitted is a
      *> reference to it in a function (8.4.3.2.4 GR8, 2014 8.4.2.2.3 GR8)
      *> and in a method (14.9.23.4 GR10, 2014 14.9.22.3 GR10), which except
      *> only a reference "as an argument or in the omitted-argument
      *> condition". Each
      *> element has the condition of its kind.
       >>TURN EC-FUNCTION-ARG-OMITTED CHECKING ON
       >>TURN EC-OO-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8182F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       LINKAGE SECTION.
       01 G PIC X(3).
       01 R PIC X.
       PROCEDURE DIVISION USING OPTIONAL G RETURNING R.
       DECLARATIVES.
       H0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-ARG-OMITTED.
       H0P.
           DISPLAY "   RAISED IN THE FUNCTION".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "R" TO R.
           SET P TO ADDRESS OF G.
           DISPLAY "FUNCTION END".
           GOBACK.
       END FUNCTION PB8182F.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8182C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 P USAGE POINTER.
       LINKAGE SECTION.
       01 G PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL G.
       DECLARATIVES.
       H0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-ARG-OMITTED.
       H0P.
           DISPLAY "   RAISED IN THE METHOD".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           SET P TO ADDRESS OF G.
           DISPLAY "METHOD END".
           GOBACK.
       END METHOD CHK.
       END FACTORY.
       END CLASS PB8182C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8182M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8182F
           CLASS PB8182C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           MOVE PB8182F (OMITTED) TO X.
           INVOKE PB8182C "CHK" USING OMITTED.
           DISPLAY "GIVEN".
           MOVE PB8182F (A) TO X.
           INVOKE PB8182C "CHK" USING A.
           STOP RUN.
       END PROGRAM PB8182M.
