      *>--- conformance-case
      *> id: method-of-an-indirect-superclass-without-override
      *> rules: [SR-11.7.3-4, 2014-SR-11.7.2-4, 2002-SR-11.6.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    method-of-an-indirect-superclass-without-override-control
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR4 a) (§2014:11.7.2 SR4 a)), where the OVERRIDE
      *> phrase is not specified: "no inherited method shall have the
      *> same method resolution signature as the method declared by
      *> this method definition". §2002:11.6.2 SR4 a) says it of the
      *> name. MISWC inherits from MISWB, which has no method of its
      *> own and inherits M from MISWA. M of MISWC has the same
      *> parameter and no OVERRIDE phrase. Fails if only the methods
      *> written in the class of the INHERITS clause are compared.
       IDENTIFICATION DIVISION.
       CLASS-ID. MISWA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS MISWA.
       IDENTIFICATION DIVISION.
       CLASS-ID. MISWB INHERITS FROM MISWA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MISWA.
       END CLASS MISWB.
       IDENTIFICATION DIVISION.
       CLASS-ID. MISWC INHERITS FROM MISWB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MISWB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "C-M".
       END METHOD M.
       END OBJECT.
       END CLASS MISWC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MISWM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM MISWM.
