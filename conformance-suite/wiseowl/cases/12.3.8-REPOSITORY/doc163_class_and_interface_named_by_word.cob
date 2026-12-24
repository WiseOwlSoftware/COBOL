      *>--- conformance-case
      *> id: doc163_class_and_interface_named_by_word
      *> rules: [GR-12.3.8.4-6, GR-12.3.8.4-9, DOC-A.1-161,
      *>    DOC-A.1-162, DOC-A.1-163, 2014-GR-12.3.7.3-6,
      *>    2014-GR-12.3.7.3-9, 2002-GR-12.2.7.3-6, 2002-GR-12.2.7.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A CLASS and an INTERFACE specifier without AS name a class and
      *> an interface of the compilation group that are declared with
      *> AS, by their words alone. §2002:12.2.7.2 SR6b and SR9b
      *> (§2014:12.3.7.2, §2023:12.3.8.3, the same rules) ask for
      *> information "for the class class-name-1" and "for the interface
      *> interface-name-2", and GR6 and GR9 leave it to the implementor
      *> how the specifier and the repository determine which one is
      *> used. WiseOwl COBOL takes the definition of the group that
      *> declares the word (docs/conformance/7/DOC-A.1-163.md).
      *>
      *> DERIVATION.
      *>   FACTORY   INVOKE D163CW runs the factory method of the class
      *>             D163CW AS "D163CX".
      *>   SPOKEN    D163CW implements D163IW AS "D163IX", so a
      *>             reference typed D163IW holds its object and SPEAK
      *>             runs the class's method.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. D163IW AS "D163IX".
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE D163IW.
       IDENTIFICATION DIVISION.
       CLASS-ID. D163CW AS "D163CX" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE D163IW.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY".
       END METHOD SAY.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS D163IW.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPOKEN".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS D163CW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D163M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D163CW
           INTERFACE D163IW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE D163CW.
       01 T USAGE OBJECT REFERENCE D163IW.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE D163CW "SAY"
           INVOKE D163CW "NEW" RETURNING O
           SET T TO O
           INVOKE T "SPEAK"
           STOP RUN.
       END PROGRAM D163M.
