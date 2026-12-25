      *>--- conformance-case
      *> id: value_object_of_subclass
      *> rules: [GR-9.3.6-L3.5, 2014-GR-9.3.6-L3.5,
      *>    2002-SR-14.8.22.2-5, SR-14.9.23.3-5, 2014-SR-14.9.22.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.5: "may be a receiving data item in a SET
      *> statement with the parameter of the invocation as a sending
      *> data item"
      *> A reference to an object of a subclass is passed by value to
      *> a parameter described with the class; a SET statement could
      *> move it there. The control of the case with an unrelated class.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. VALOBJCA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE VALOBJCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. VALOBJCX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE VALOBJCA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS VALOBJCA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS VALOBJCX.
       IDENTIFICATION DIVISION.
       CLASS-ID. VALOBJCY INHERITS FROM VALOBJCX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS VALOBJCX.
       END CLASS VALOBJCY.
       IDENTIFICATION DIVISION.
       CLASS-ID. VALOBJCZ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS VALOBJCZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. VALOBJCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS VALOBJCX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE VALOBJCX.
       PROCEDURE DIVISION USING BY VALUE L.
           IF L = NULL DISPLAY "NULL" ELSE DISPLAY "GIVEN" END-IF.
       END METHOD M.
       END OBJECT.
       END CLASS VALOBJCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOBJC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS VALOBJCK
           CLASS VALOBJCY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE VALOBJCK.
       01 V USAGE OBJECT REFERENCE VALOBJCY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE VALOBJCK "NEW" RETURNING O
           INVOKE VALOBJCY "NEW" RETURNING V
           INVOKE O "M" USING BY VALUE V
           STOP RUN.
       END PROGRAM VALOBJC.
