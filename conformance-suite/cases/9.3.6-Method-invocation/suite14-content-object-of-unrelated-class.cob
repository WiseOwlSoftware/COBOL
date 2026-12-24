      *>--- conformance-case
      *> id: suite14-content-object-of-unrelated-class
      *> rules: [GR-9.3.6-L3.4, 2014-GR-9.3.6-L3.4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "A syntax rule of
      *>    INVOKE asks of a typed invocation what this matching rule
      *>    asks"}
      *> control: suite14_content_object_of_subclass
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.4: "may be a receiving data item in a SET
      *> statement with the parameter of the invocation as a sending
      *> data item"
      *> The argument is a reference to an object of a class that is not
      *> the class of the parameter or a subclass of it, so a SET
      *> statement could not move it there and no method matches.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W10M8BXBA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W10M8BXBA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W10M8BXBX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W10M8BXBA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W10M8BXBA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W10M8BXBX.
       IDENTIFICATION DIVISION.
       CLASS-ID. W10M8BXBY INHERITS FROM W10M8BXBX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W10M8BXBX.
       END CLASS W10M8BXBY.
       IDENTIFICATION DIVISION.
       CLASS-ID. W10M8BXBZ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS W10M8BXBZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. W10M8BXBK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS W10M8BXBX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE W10M8BXBX.
       PROCEDURE DIVISION USING L.
           IF L = NULL DISPLAY "NULL" ELSE DISPLAY "GIVEN" END-IF.
       END METHOD M.
       END OBJECT.
       END CLASS W10M8BXBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W10M8BXB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W10M8BXBK
           CLASS W10M8BXBZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W10M8BXBK.
       01 V USAGE OBJECT REFERENCE W10M8BXBZ.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W10M8BXBK "NEW" RETURNING O
           INVOKE W10M8BXBZ "NEW" RETURNING V
<<         INVOKE O "M" USING BY CONTENT V
           STOP RUN.
       END PROGRAM W10M8BXB.
