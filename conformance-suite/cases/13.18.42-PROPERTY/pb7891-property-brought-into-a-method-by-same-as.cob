      *>--- conformance-case
      *> id: pb7891-property-brought-into-a-method-by-same-as
      *> rules: [SR-13.18.42.3-1, 2002-SR-13.16.40.2-1,
      *>    2014-SR-13.18.42.2-1, GR-13.18.49.4-1,
      *>    2002-GR-13.16.47.3-1, 2014-GR-13.18.49.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> §2023:13.18.42.3 SR1: "The PROPERTY clause may be specified
      *> only in the working-storage section of a factory definition or
      *> an instance definition." W has it there; N, SAME AS W, has it
      *> (§2023:13.18.49.4 GR1) in a method.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7891H INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N SAME AS W.
       PROCEDURE DIVISION.
       SHOW-PARA.
           DISPLAY N.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB7891H.
