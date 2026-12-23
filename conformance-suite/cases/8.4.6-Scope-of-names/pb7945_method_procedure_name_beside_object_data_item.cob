      *>--- conformance-case
      *> id: pb7945_method_procedure_name_beside_object_data_item
      *> rules: [GR-8.4.6.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7945 - 8.4.6.1: "When identically named items exist,
      *> a source element's reference to such a name, even when it is a
      *> different type of user-defined word, is to the item which that
      *> source element describes rather than to the item, possessing
      *> the same name, described in another source element". COBOL-85:
      *> X.1.3.8; COBOL-2002 and 2014: 8.4.5, the same words.
      *> A method definition is a source element contained in its
      *> object definition, whose data-names are global names
      *> (8.4.6.2.2). HI describes no NM and names the object's item;
      *> the method NM declares its own word and never refers to the
      *> item.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7945MC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM PIC X(3) VALUE "obj".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
       M.
           DISPLAY NM.
       END METHOD HI.
       IDENTIFICATION DIVISION.
       METHOD-ID. NM.
       PROCEDURE DIVISION.
       M.
           DISPLAY "method NM".
       END METHOD NM.
       END OBJECT.
       END CLASS PB7945MC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7945MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB7945MC.
       PROCEDURE DIVISION.
           INVOKE PB7945MC "NEW" RETURNING O.
           INVOKE O "HI".
           INVOKE O "NM".
           STOP RUN.
       END PROGRAM PB7945M.
