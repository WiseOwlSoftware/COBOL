      *>--- conformance-case
      *> id: class_arithmetic_standard_applies_to_its_methods
      *> rules: [2002-GR-11.8.3-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:11.8.3 GR1: "The clauses in the OPTIONS paragraph apply
      *> to the source element in which they are specified and to all
      *> source elements contained in that source element unless
      *> overridden by a clause in an OPTIONS paragraph in a contained
      *> source element." The source element is a class. Its methods
      *> MF, of the factory, and MO, of the object, have no OPTIONS
      *> paragraph, so STANDARD of the class governs them.
      *> §2002:8.8.1.3.1.3 item 3: a standard intermediate data item is
      *> rounded to 31 digits when it is moved to a resultant without
      *> ROUNDED, so 1 / 3 * 3 stores 1.00. An arithmetic that keeps
      *> the quotient as a truncated decimal stores 0.99. Fails if a
      *> method starts from the default arithmetic.
       IDENTIFICATION DIVISION.
       CLASS-ID. CASMC INHERITS FROM BASE.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9V99 VALUE 0.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R = 1 / 3 * 3
           MOVE R TO E
           DISPLAY "FACTORY " E.
       END METHOD MF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9V99 VALUE 0.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R = 1 / 3 * 3
           MOVE R TO E
           DISPLAY "OBJECT " E.
       END METHOD MO.
       END OBJECT.
       END CLASS CASMC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CASMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CASMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CASMC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CASMC "MF"
           INVOKE CASMC "NEW" RETURNING O
           INVOKE O "MO"
           STOP RUN.
       END PROGRAM CASMP.
