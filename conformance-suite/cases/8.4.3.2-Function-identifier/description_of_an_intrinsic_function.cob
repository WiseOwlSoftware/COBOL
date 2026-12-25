      *>--- conformance-case
      *> id: description_of_an_intrinsic_function
      *> rules: [2002-GR-8.4.2.2.3-1, 2014-GR-8.4.2.2.3-1,
      *>    GR-8.4.3.2.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.3 GR1: "the temporary data item is an elementary
      *> data item whose description and category are specified by the
      *> definition of that intrinsic function".
      *> UPPER-CASE is an alphanumeric function and NUMVAL a numeric
      *> one. Of X, which holds 0042, the first gives four characters,
      *> which are not 42 followed by spaces, and the second the number,
      *> which is equal to 42 and is edited with its zeros suppressed. A
      *> compiler that gives both the same description has one of the
      *> lines wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNDESC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0042".
       01 E PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION UPPER-CASE (X) = "42"
               DISPLAY "UPPER-CASE NUMERIC"
           ELSE DISPLAY "UPPER-CASE ALPHANUMERIC" END-IF
           IF FUNCTION NUMVAL (X) = 42 DISPLAY "NUMVAL NUMERIC"
           ELSE DISPLAY "NUMVAL ALPHANUMERIC" END-IF
           MOVE FUNCTION NUMVAL (X) TO E
           DISPLAY "[" E "]"
           STOP RUN.
