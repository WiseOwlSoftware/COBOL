      *>--- conformance-case
      *> id: pb1167-any-length-returning-property-method-control
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1167-any-length-returning-property-method:
      *> the same method and returning item, but the method is no
      *> property method; accepted.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1167N2C.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
       METHOD-P.
           MOVE "AB" TO R
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1167N2C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1167N2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM PB1167N2.
