      *>--- conformance-case
      *> id: pb1167-any-length-returning-property-method
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1167-any-length-returning-property-method-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR2: "The ANY LENGTH clause may be specified
      *> only in an elementary level 1 entry in the linkage section of
      *> a function, of a contained program, or of a method that is not
      *> a property method." (§2002:13.16.2.2 SR1 and §2014:13.18.2.2
      *> SR2 say the same.)
      *> This leg: the returning item of a GET PROPERTY method. The
      *> returning item of another method may have the clause (SR3 b),
      *> but this method is a property method. A compiler that asks
      *> about SET PROPERTY methods only accepts it. (kb/Work PB1167)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1167N2C.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY P1.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01  R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
       METHOD-P.
           MOVE "AB" TO R
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PB1167N2C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1167N2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM PB1167N2.
