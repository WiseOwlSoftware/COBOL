      *>--- conformance-case
      *> id: dr3_class_externalized_name_in_repository_first
      *> rules: [SR-12.3.8.3-4, SR-12.3.8.3-6, SR-12.3.8.3-7,
      *>    SR-12.3.8.3-9, GR-12.3.8.4-5, GR-12.3.8.4-6,
      *>    GR-12.3.8.4-8, GR-12.3.8.4-9, DOC-A.1-161,
      *>    DOC-A.1-162, 2014-SR-12.3.7.2-6,
      *>    2014-SR-12.3.7.2-9, 2014-GR-12.3.7.3-6,
      *>    2014-GR-12.3.7.3-9, 2002-SR-12.2.7.2-6,
      *>    2002-SR-12.2.7.2-9, 2002-GR-12.2.7.3-6,
      *>    2002-GR-12.2.7.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> files: [dr3_class_order_lib.cbl]
      *> build: ["dr3_class_order_lib.cbl > D3LL", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. A CLASS or INTERFACE specifier writes a
      *> word that a definition of the external repository has as
      *> its externalized name and a definition of the compilation
      *> group as its declared name. §2023:12.3.8.4 GR6 and GR9
      *> (§2014:12.3.7.3, §2002:12.2.7.3) leave to the implementor
      *> which one is used; determination D-R3
      *> (docs/conformance/3/D-R3.md) takes the externalized name
      *> before the word, the parameterized definitions with the
      *> others, and warns COBOL2969 of the group's.
      *>
      *> DERIVATION.
      *>
      *>   LIB-PARAMETERIZED  D3LT: the library's D3LP, expanded; the
      *>                      group's plain D3LT is not expandable.
      *>   LIB-PLAIN          D3LV: the library's D3LQ, not the
      *>                      group's parameterized D3LV.
      *>   LIB-CLASS          D3LC: the library's D3LZ, not the
      *>                      group's class D3LC AS "D3LD".
      *>   LIB-EXTERNALIZED   D3LM: both in the library.
      *>   EXPANSION          D3LI: the library's parameterized
      *>                      interface, expanded and implemented.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3LG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D3LA
           CLASS D3LK
           CLASS D3LT
           CLASS D3LU EXPANDS D3LT USING D3LA
           CLASS D3LV
           CLASS D3LC
           CLASS D3LM
           CLASS D3LO EXPANDS D3LM USING D3LA
           INTERFACE D3LI
           INTERFACE D3LIU EXPANDS D3LI USING D3LA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE D3LIU.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE D3LU "SAY"
           INVOKE D3LV "SAY"
           INVOKE D3LC "SAY"
           INVOKE D3LO "SAY"
           INVOKE D3LK "NEW" RETURNING O
           INVOKE O "SPEAK"
           STOP RUN.
       END PROGRAM D3LG.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3LA
           INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "ACTUAL".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3LA.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3LT AS "D3LTX"
           INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "GROUP-PLAIN".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3LT.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3LV AS "D3LVX"
           INHERITS FROM BASE USING F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS F.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "GROUP-PARAMETERIZED".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3LV.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3LC AS "D3LD"
           INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "GROUP-CLASS".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3LC.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. D3LI AS "D3LIX".
       PROCEDURE DIVISION.
       METHOD-ID. WHISPER.
       PROCEDURE DIVISION.
       END METHOD WHISPER.
       END INTERFACE D3LI.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3LK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS D3LA
           INTERFACE D3LI
           INTERFACE D3LIU EXPANDS D3LI USING D3LA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS D3LIU.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "EXPANSION".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS D3LK.
