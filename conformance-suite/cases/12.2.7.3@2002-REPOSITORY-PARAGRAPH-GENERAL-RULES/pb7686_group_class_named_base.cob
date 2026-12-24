      *>--- conformance-case
      *> id: pb7686_group_class_named_base
      *> rules: [2002-GR-12.2.7.3-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7686. The compilation group defines a class BASE.
      *> How the class of a specifier is chosen is the implementor's
      *> (§2002:12.2.7.3 GR6): a class the group defines wins over
      *> the standard class. SUBJ therefore inherits the group's BASE
      *> and its factory method HELLO.
       IDENTIFICATION DIVISION.
       CLASS-ID. BASE.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "GROUP BASE".
       END METHOD HELLO.
       END FACTORY.
       END CLASS BASE.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBJ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS SUBJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUBJ.
       PROCEDURE DIVISION.
           INVOKE SUBJ "HELLO"
           STOP RUN.
       END PROGRAM JMAIN.
