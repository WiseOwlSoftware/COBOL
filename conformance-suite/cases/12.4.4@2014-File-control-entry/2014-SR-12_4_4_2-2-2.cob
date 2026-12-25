      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-2-2
      *> rules: [2014-SR-12.4.4.2-2, 2002-SR-12.3.4.2-2, SR-12.4.5.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_2-2-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR2 (§2014:12.4.4.2 SR2 and §2002:12.3.4.2 SR2
      *> the same): "A given file-name may be specified in only one
      *> SELECT clause within a factory, function, object, or program."
      *> The object selects G twice.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021KA INHERITS BASE.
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
           SELECT G ASSIGN TO "s021g.dat".
<<         SELECT G ASSIGN TO "s021g2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 G-R PIC X(4).
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S021KA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M3.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M3.
