      *>--- conformance-case
      *> id: suite14_content_object_of_subclass
      *> rules: [GR-9.3.6-L3.4, 2014-GR-9.3.6-L3.4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.4: "may be a receiving data item in a SET
      *> statement with the parameter of the invocation as a sending
      *> data item"
      *> A reference to an object of a subclass is passed by content to
      *> a parameter described with the class; a SET statement could
      *> move it there. The control of the case with an unrelated class.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WQ80TTKA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE WQ80TTKA.
       IDENTIFICATION DIVISION.
       CLASS-ID. WQ80TTKX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WQ80TTKA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WQ80TTKA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS WQ80TTKX.
       IDENTIFICATION DIVISION.
       CLASS-ID. WQ80TTKY INHERITS FROM WQ80TTKX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WQ80TTKX.
       END CLASS WQ80TTKY.
       IDENTIFICATION DIVISION.
       CLASS-ID. WQ80TTKZ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS WQ80TTKZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. WQ80TTKK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS WQ80TTKX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE WQ80TTKX.
       PROCEDURE DIVISION USING L.
           IF L = NULL DISPLAY "NULL" ELSE DISPLAY "GIVEN" END-IF.
       END METHOD M.
       END OBJECT.
       END CLASS WQ80TTKK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQ80TTK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WQ80TTKK
           CLASS WQ80TTKY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WQ80TTKK.
       01 V USAGE OBJECT REFERENCE WQ80TTKY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WQ80TTKK "NEW" RETURNING O
           INVOKE WQ80TTKY "NEW" RETURNING V
           INVOKE O "M" USING BY CONTENT V
           STOP RUN.
       END PROGRAM WQ80TTK.
