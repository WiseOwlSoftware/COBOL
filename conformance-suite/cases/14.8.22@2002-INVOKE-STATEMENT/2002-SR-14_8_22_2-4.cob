      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-4
      *> rules: [2002-SR-14.8.22.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR4: what method literal-1 may name for each
      *> description of identifier-1. a) and b): a class-name with
      *> and without FACTORY. c) and d): ACTIVE-CLASS with and
      *> without FACTORY, the interfaces of the class that contains
      *> the INVOKE. e) An interface-name. f) and g): SELF in a
      *> factory and in an instance method. h) and i): SUPER in them,
      *> the interfaces of a class inherited. The class INVKIND
      *> overrides the methods of its superclass INVKSUP, so the line
      *> each INVOKE displays shows which method it reached.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. INVKINT.
       PROCEDURE DIVISION.
       METHOD-ID. IM.
       END METHOD IM.
       END INTERFACE INVKINT.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVKSUP INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "  FACTORY METHOD OF INVKSUP".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. IM.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "  INSTANCE METHOD OF INVKSUP".
       END METHOD IM.
       END OBJECT.
       END CLASS INVKSUP.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVKIND INHERITS FROM INVKSUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVKSUP
           INTERFACE INVKINT.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM OVERRIDE.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "  FACTORY METHOD OF INVKIND".
       END METHOD FM.
       METHOD-ID. FCALLS.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 AF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
       P-1.
           SET AF TO SELF
           DISPLAY "C ACTIVE-CLASS FACTORY"
           INVOKE AF "FM"
           DISPLAY "F SELF, FACTORY METHOD"
           INVOKE SELF "FM"
           DISPLAY "H SUPER, FACTORY METHOD"
           INVOKE SUPER "FM".
       END METHOD FCALLS.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS INVKINT.
       PROCEDURE DIVISION.
       METHOD-ID. IM OVERRIDE.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "  INSTANCE METHOD OF INVKIND".
       END METHOD IM.
       METHOD-ID. ICALLS.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 AI USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       P-1.
           SET AI TO SELF
           DISPLAY "D ACTIVE-CLASS"
           INVOKE AI "IM"
           DISPLAY "G SELF, INSTANCE METHOD"
           INVOKE SELF "IM"
           DISPLAY "I SUPER, INSTANCE METHOD"
           INVOKE SUPER "IM".
       END METHOD ICALLS.
       END OBJECT.
       END CLASS INVKIND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVKPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVKIND
           INTERFACE INVKINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OF1 USAGE OBJECT REFERENCE FACTORY OF INVKIND.
       01 OB1 USAGE OBJECT REFERENCE INVKIND.
       01 OI1 USAGE OBJECT REFERENCE INVKINT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET OF1 TO INVKIND
           INVOKE INVKIND "NEW" RETURNING OB1
           SET OI1 TO OB1
           DISPLAY "A CLASS-NAME, FACTORY"
           INVOKE OF1 "FM"
           DISPLAY "B CLASS-NAME"
           INVOKE OB1 "IM"
           DISPLAY "E INTERFACE-NAME"
           INVOKE OI1 "IM"
           INVOKE OF1 "FCALLS"
           INVOKE OB1 "ICALLS"
           STOP RUN.
       END PROGRAM INVKPRG.
