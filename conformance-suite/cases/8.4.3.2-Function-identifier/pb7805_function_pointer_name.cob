      *>--- conformance-case
      *> id: pb7805_function_pointer_name
      *> rules: [SR-8.4.3.2.3-4, 2014-SR-8.4.2.2.2-4,
      *>    2014-FMT-8.4.2.2.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO SR4 of the function-identifier (2014 8.4.2.2.2, 2023
      *> 8.4.3.2.3): "Function-pointer-name-1 shall be defined as a
      *> function-pointer data item." FP is one and holds the address
      *> of FNDB, which returns twice its argument: 42.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNDB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X * 2.
           GOBACK.
       END FUNCTION FNDB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ISFPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FNDB.
       01 NOTFP USAGE POINTER.
       01 R PIC 9(4).
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
           SET FP TO ADDRESS OF FUNCTION FNDB
           MOVE FUNCTION FP (21) TO R
           MOVE R TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM ISFPT.
