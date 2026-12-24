      *>--- conformance-case
      *> id: g2opr02-property-not-in-repository
      *> rules: [2002-SR-8.4.2.9.2-1, 2014-SR-8.4.2.9.2-1,
      *>    SR-8.4.3.9.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2opr02-property-in-repository
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.9.2 SR1, §2014:8.4.2.9.2 SR1, §2023:8.4.3.9.3
      *> SR1: "Property-name-1 shall be an object property specified
      *> in the REPOSITORY paragraph."
      *> The marked statement names the property BAL of an object of
      *> the class G2OPRE. The class has that property, but the
      *> REPOSITORY paragraph of the program names the class alone.
      *> Fails if a compiler takes the property from the class
      *> without its name in the paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPRE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE G2OPRE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2OPRE "NEW" RETURNING A.
<<         MOVE 1234 TO BAL OF A.
           INVOKE A "SHOW".
           STOP RUN.
       END PROGRAM G2OPR02.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPRE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BAL PIC 9(4) PROPERTY.
       01  BAL-E PIC ZZZ9.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       SHOW-PARA.
           MOVE BAL TO BAL-E.
           DISPLAY "BAL=" BAL-E.
       END METHOD SHOW.
       END OBJECT.
       END CLASS G2OPRE.
