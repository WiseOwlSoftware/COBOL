      *>--- conformance-case
      *> id: suite14_pointer_and_object_items_null
      *> rules: [GR-13.18.63.4-4, 2014-GR-13.18.63.3-4,
      *>    2002-GR-13.16.61.3-4, GR-13.18.60.4-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.3 GR4: "data items of class object and class
      *> pointer are initialized to null"
      *> Items of class pointer and class object have the value null
      *> when the run unit starts, and in storage that ALLOCATE
      *> INITIALIZED obtains, with no statement of the program having
      *> set them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1N6OI6K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE PROGRAM-POINTER.
       01 O1 USAGE OBJECT REFERENCE.
       01 T3 IS TYPEDEF STRONG.
          05 P3 USAGE POINTER.
       01 G3 TYPE T3 BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           IF P1 = NULL DISPLAY "POINTER" END-IF
           IF P2 = NULL DISPLAY "PROGRAM-POINTER" END-IF
           IF O1 = NULL DISPLAY "OBJECT" END-IF
           ALLOCATE G3 INITIALIZED
           IF P3 = NULL DISPLAY "BASED POINTER" END-IF
           STOP RUN.
