      *>--- conformance-case
      *> id: active_class_in_factory_and_object_working_storage
      *> rules: [SR-13.18.60.3-16, 2014-SR-13.18.60.2-16,
      *>    2002-SR-13.16.58.2-15, GR-13.18.60.4-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR16: "The ACTIVE-CLASS phrase may be specified
      *> only in a factory definition, an instance definition, or the
      *> linkage or local-storage section of a method definition." FAW is
      *> in the working-storage section of a factory definition, AW in
      *> the one of an instance definition.
      *> Each names the class of the object that the method was invoked
      *> with: the methods inherited by ACWSPD find the TAG and WHO of
      *> ACWSPD.
      *> Fails if an entry is refused, or if the item is of the class
      *> that defines the method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACWSPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACWSPC
           CLASS ACWSPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE ACWSPC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE ACWSPC "FMK".
           INVOKE ACWSPD "FMK".
           INVOKE ACWSPC "NEW" RETURNING O.
           INVOKE O "MK".
           INVOKE ACWSPD "NEW" RETURNING O.
           INVOKE O "MK".
           STOP RUN.
       END PROGRAM ACWSPM.

       IDENTIFICATION DIVISION.
       CLASS-ID. ACWSPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FAW USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-C".
       END METHOD TAG.
       METHOD-ID. FMK.
       PROCEDURE DIVISION.
       MAIN.
           SET FAW TO SELF.
           INVOKE FAW "TAG".
       END METHOD FMK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AW USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO-C".
       END METHOD WHO.
       METHOD-ID. MK.
       PROCEDURE DIVISION.
       MAIN.
           SET AW TO SELF.
           INVOKE AW "WHO".
       END METHOD MK.
       END OBJECT.
       END CLASS ACWSPC.

       IDENTIFICATION DIVISION.
       CLASS-ID. ACWSPD INHERITS FROM ACWSPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACWSPC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-D".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO-D".
       END METHOD WHO.
       END OBJECT.
       END CLASS ACWSPD.
