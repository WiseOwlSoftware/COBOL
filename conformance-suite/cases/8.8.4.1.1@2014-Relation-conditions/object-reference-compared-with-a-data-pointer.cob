      *>--- conformance-case
      *> id: object-reference-compared-with-a-data-pointer
      *> rules: [2002-SR-8.8.4.1.1.2-5, 2014-SR-8.8.4.1.1.2-5,
      *>    SR-8.8.4.2.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: object-reference-compared-with-a-data-pointer-control
      *>---
      *> §2014:8.8.4.1.1.2 SR5: "Identifier-3 and identifier-4 shall
      *> reference data items of class pointer or object, and both shall
      *> be of the same category." O is of class object and P of class
      *> pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 O2 USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET O TO NULL.
           SET O2 TO NULL.
           SET P TO NULL.
<<         IF O = P
               DISPLAY "SAME"
           END-IF.
           DISPLAY "OK".
           STOP RUN.
