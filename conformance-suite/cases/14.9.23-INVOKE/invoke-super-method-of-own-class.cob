      *>--- conformance-case
      *> id: invoke-super-method-of-own-class
      *> rules: [2002-SR-14.8.22.2-4, 2014-SR-14.9.22.2-4,
      *>    SR-14.9.23.3-4, SR-8.4.3.8.3-7, 2014-SR-8.4.2.8.2-7,
      *>    2002-SR-8.4.2.8.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-super-method-of-own-class-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR4 i): "If identifier-1 references the
      *> predefined object reference SUPER and the method containing the
      *> INVOKE statement is an instance method, literal-1 shall be the
      *> name of a method contained in the instance interface of a class
      *> inherited by the class containing the INVOKE statement." The
      *> text is SR4 i) of §2014:14.9.22.2 and §2002:14.8.22.2 too. OWN
      *> is an instance method of the class INVSUOWB, which contains the
      *> marked statement. The inherited class INVSUOWA has no such
      *> method.
      *> Fails if the name after SUPER is looked up in the containing
      *> class, as for SELF.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVSUOWA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OLD.
       PROCEDURE DIVISION.
           DISPLAY "OLD".
       END METHOD OLD.
       END OBJECT.
       END CLASS INVSUOWA.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVSUOWB INHERITS FROM INVSUOWA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVSUOWA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OWN.
       PROCEDURE DIVISION.
           DISPLAY "OWN".
       END METHOD OWN.
       METHOD-ID. GO-ON.
       PROCEDURE DIVISION.
           INVOKE SUPER "OLD".
<<         INVOKE SUPER "OWN".
       END METHOD GO-ON.
       END OBJECT.
       END CLASS INVSUOWB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVSUOW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVSUOWB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE INVSUOWB.
       PROCEDURE DIVISION.
           INVOKE INVSUOWB "NEW" RETURNING O.
           INVOKE O "GO-ON".
           STOP RUN.
       END PROGRAM INVSUOW.
