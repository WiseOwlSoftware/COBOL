      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-1
      *> rules: [2014-SR-13.18.42.2-1, 2002-SR-13.16.40.2-1,
      *>    SR-13.18.42.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_42_2-1-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.42.2 SR1 (§2002:13.16.40.2 SR1, §2023:13.18.42.3
      *> SR1): "The PROPERTY clause may be specified only in the
      *> working-storage section of a factory definition or an
      *> instance definition." R stands in the file section of the
      *> instance definition, W in its working-storage section. Fails
      *> if every section of an instance definition is taken.
       IDENTIFICATION DIVISION.
       CLASS-ID. PC3 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pc3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
<<     01 R PIC 9 PROPERTY.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 0 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PC3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PC3P.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM PC3P.
