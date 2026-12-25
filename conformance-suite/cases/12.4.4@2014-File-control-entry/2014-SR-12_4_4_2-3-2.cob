      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-3-2
      *> rules: [2014-SR-12.4.4.2-3, 2002-SR-12.3.4.2-3, SR-12.4.5.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_2-2-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR3 (§2014:12.4.4.2 SR3 and §2002:12.3.4.2 SR3
      *> the same): each file-name of a SELECT clause shall have a file
      *> description entry or a sort-merge file description entry "in the
      *> file section of the factory, function, object, or program in
      *> which the SELECT clause is specified". The object selects G and
      *> does not describe it.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021KB INHERITS BASE.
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
<<         SELECT G ASSIGN TO "s021g.dat".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DUMMY PIC X.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S021KB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M7.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M7.
