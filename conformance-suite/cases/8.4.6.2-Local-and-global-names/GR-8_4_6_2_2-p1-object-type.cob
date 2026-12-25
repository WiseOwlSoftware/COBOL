      *>--- conformance-case
      *> id: GR-8_4_6_2_2-p1-object-type
      *> rules: [GR-8.4.6.2.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.2 p1: "A constant-name, data-name, record-name,
      *> file-name, or type-name declared in a source element for an
      *> object definition, whether factory or instance, is a global
      *> name." The type T2 of the factory and the type T3 of the object
      *> are used in a method of each.
      *> Derivation: T2 is PIC X(2), so "ABCDE" is cut to AB; T3 is PIC
      *> X(3), so it is cut to
      *> ABC. Z shows each with spaces after it.
       IDENTIFICATION DIVISION.
       CLASS-ID. TYPESCOPE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2 TYPEDEF PIC X(2).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  Y TYPE T2.
       01  Z PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDE" TO Y
           MOVE Y TO Z
           DISPLAY "[" Z "]".
       END METHOD SHOWF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T3 TYPEDEF PIC X(3).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  Y TYPE T3.
       01  Z PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDE" TO Y
           MOVE Y TO Z
           DISPLAY "[" Z "]".
       END METHOD SHOWO.
       END OBJECT.
       END CLASS TYPESCOPE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPESCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS TYPESCOPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE TYPESCOPE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE TYPESCOPE "SHOWF"
           INVOKE TYPESCOPE "NEW" RETURNING O
           INVOKE O "SHOWO"
           STOP RUN.
       END PROGRAM TYPESCM.
