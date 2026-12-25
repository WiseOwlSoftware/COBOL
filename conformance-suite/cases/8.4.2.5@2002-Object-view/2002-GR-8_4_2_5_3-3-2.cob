      *>--- conformance-case
      *> id: 2002-GR-8_4_2_5_3-3-2
      *> rules: [2002-GR-8.4.2.5.3-3, 2014-GR-8.4.2.5.3-3,
      *>    GR-8.4.3.5.4-3, 2002-GR-14.7-p2, 2014-GR-14.8-p2,
      *>    2002-GR-8.4.2.5.3-5, 2014-GR-8.4.2.5.3-5, GR-8.4.3.5.4-5,
      *>    2002-GR-8.4.2.5.3-2, 2014-GR-8.4.2.5.3-2, GR-8.4.3.5.4-2,
      *>    2002-GR-8.4.2.5.3-4, 2014-GR-8.4.2.5.3-4, GR-8.4.3.5.4-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.10, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.5.3 GR3 (§2014:8.4.2.5.3 GR3, §2023:8.4.3.5.4
      *> GR3), of AS FACTORY OF class-name-1: "If the object referenced
      *> by identifier-1 is not the factory object of class-name-1 or
      *> the factory object of a subclass of class-name-1, the
      *> EC-OO-CONFORMANCE exception condition is set to exist". GR5 is
      *> the same rule with ONLY and without the subclass.
      *> FC is a subclass of FB, so its factory object passes; that of
      *> FX does not. The object that NEW of FB returns is of the class
      *> FB, but it is no factory object: neither view passes.
      *> GR2 and GR4 are the reverse, a view without FACTORY: "If the
      *> object referenced by identifier-1 is not an object of
      *> object-class-name-1" the same condition is set to exist. The
      *> factory object of FB is not an object of FB, so the views AS
      *> FB and AS FB ONLY do not take it.
      *> Fails if the view compares the class alone.
       >>TURN EC-OO-CONFORMANCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FB
           CLASS FC
           CLASS FX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OFU USAGE OBJECT REFERENCE.
       01 OFB USAGE OBJECT REFERENCE FACTORY OF FB.
       01 OFO USAGE OBJECT REFERENCE FACTORY OF FB ONLY.
       01 OI  USAGE OBJECT REFERENCE FB.
       01 OIO USAGE OBJECT REFERENCE FB ONLY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-CONFORMANCE.
       H-P.
           DISPLAY "HANDLED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET OFU TO FC.
           SET OFB TO OFU AS FACTORY OF FB.
           INVOKE OFB "WHO".
           DISPLAY "AFTER-FC".
           SET OFU TO FX.
           SET OFB TO OFU AS FACTORY OF FB.
           DISPLAY "AFTER-FX".
           INVOKE FB "NEW" RETURNING OFU.
           SET OFB TO OFU AS FACTORY OF FB.
           DISPLAY "AFTER-INSTANCE".
           SET OFO TO OFU AS FACTORY OF FB ONLY.
           DISPLAY "AFTER-INSTANCE-ONLY".
           SET OFU TO FB.
           SET OI TO OFU AS FB.
           DISPLAY "AFTER-FACTORY".
           SET OIO TO OFU AS FB ONLY.
           DISPLAY "AFTER-FACTORY-ONLY".
           STOP RUN.
       END PROGRAM MAINP.

       IDENTIFICATION DIVISION.
       CLASS-ID. FA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHOA.
       PROCEDURE DIVISION.
           DISPLAY "FA-FACT".
       END METHOD WHOA.
       END FACTORY.
       END CLASS FA.

       IDENTIFICATION DIVISION.
       CLASS-ID. FB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "FB-FACT".
       END METHOD WHO.
       END FACTORY.
       END CLASS FB.

       IDENTIFICATION DIVISION.
       CLASS-ID. FC INHERITS FROM FA FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FA
           CLASS FB.
       END CLASS FC.

       IDENTIFICATION DIVISION.
       CLASS-ID. FX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS FX.
