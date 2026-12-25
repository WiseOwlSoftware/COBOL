      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-2-legal
      *> rules: [2014-SR-12.4.4.2-2, 2002-SR-12.3.4.2-2, SR-12.4.5.2-2,
      *>    2014-SR-12.4.4.2-3, 2002-SR-12.3.4.2-3, SR-12.4.5.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR2 (§2014:12.4.4.2 SR2 and §2002:12.3.4.2 SR2
      *> the same): "A given file-name may be specified in only one
      *> SELECT clause within a factory, function, object, or program."
      *> The factory and the object of one class each select F once and
      *> each describe it in the file section of their own (SR3), so
      *> the group is legal, and its program prints OK.
      *> Fails at a compiler that counts the SELECT clauses of a class
      *> as those of one unit. The control of 2014-SR-12_4_4_2-3-4.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s021f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s021f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S021K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M5.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M5.
