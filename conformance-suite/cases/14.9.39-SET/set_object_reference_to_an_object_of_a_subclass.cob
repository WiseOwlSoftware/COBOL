      *>--- conformance-case
      *> id: set_object_reference_to_an_object_of_a_subclass
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12, 2002-SR-8.4.5.3-p5,
      *>    2014-SR-8.4.5.3-p5, SR-8.4.6.4-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR12 (§2014:14.9.35.2 SR12, §2002:14.8.35.2
      *> SR12), the receiver described with the class SETSUBB:
      *> a) a sender described with a class: "the same class or a
      *> subclass", and "the presence or absence of the FACTORY phrase
      *> shall be the same": F2 and F1 have FACTORY both.
      *> b) a sender described with ACTIVE-CLASS: the class that contains
      *> it, SETSUBD, is a subclass of SETSUBB. GO-O has no FACTORY on
      *> either side, GO-F has it on both.
      *> The method WHO of SETSUBD overrides that of SETSUBB, so the text
      *> shows which object the receiver references.
      *> Fails if an ACTIVE-CLASS sender is admitted only in the class
      *> of the receiver, or if a sender with FACTORY is refused though
      *> the receiver has it too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSUBM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SETSUBB
           CLASS SETSUBD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE OBJECT REFERENCE FACTORY OF SETSUBD.
       01 F2 USAGE OBJECT REFERENCE FACTORY OF SETSUBB.
       01 O USAGE OBJECT REFERENCE SETSUBD.
       PROCEDURE DIVISION.
       M-P.
           SET F1 TO SETSUBD
           SET F2 TO F1
           DISPLAY "CLASS SENDER"
           INVOKE F2 "WHO"
           DISPLAY "ACTIVE-CLASS SENDER, FACTORY"
           INVOKE SETSUBD "GO-F"
           DISPLAY "ACTIVE-CLASS SENDER, OBJECT"
           INVOKE SETSUBD "NEW" RETURNING O
           INVOKE O "GO-O"
           STOP RUN.
       END PROGRAM SETSUBM.
       IDENTIFICATION DIVISION.
       CLASS-ID. SETSUBB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY B".
       END METHOD WHO.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT B".
       END METHOD WHO.
       END OBJECT.
       END CLASS SETSUBB.
       IDENTIFICATION DIVISION.
       CLASS-ID. SETSUBD INHERITS FROM SETSUBB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SETSUBB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY D".
       END METHOD WHO.
       METHOD-ID. GO-F.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 R USAGE OBJECT REFERENCE FACTORY OF SETSUBB.
       PROCEDURE DIVISION.
           SET A TO SELF
           SET R TO A
           INVOKE R "WHO".
       END METHOD GO-F.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT D".
       END METHOD WHO.
       METHOD-ID. GO-O.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 R USAGE OBJECT REFERENCE SETSUBB.
       PROCEDURE DIVISION.
           SET A TO SELF
           SET R TO A
           INVOKE R "WHO".
       END METHOD GO-O.
       END OBJECT.
       END CLASS SETSUBD.
