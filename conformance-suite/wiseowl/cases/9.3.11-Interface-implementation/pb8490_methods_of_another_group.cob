      *>--- conformance-case
      *> id: pb8490_methods_of_another_group
      *> rules: [SR-11.8.3-2, GR-9.3.8.2.3-2, GR-14.2.3-8, SR-12.3.8.3-6,
      *>    SR-12.3.8.3-9]
      *> accept: {from: 2002}
      *> files: [pb8490_method_forms_lib.cbl,
      *>    pb8490_method_classes_lib.cbl]
      *> build: ["pb8490_method_forms_lib.cbl > P8490FRM",
      *>    "pb8490_method_classes_lib.cbl > P8490CLS", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8490. 9.3.11: "The implementing class shall implement
      *> all the method specifications defined for the implemented
      *> interface definition", and 11.8.3 syntax rule 2 asks that the
      *> object interface conform to it. An interface, a class that
      *> implements it and a class that inherits and overrides are each
      *> in a compilation group of their own, and the descriptions of
      *> their formal parameters are the same, so they conform whatever
      *> each procedure division does with its items. A formal parameter
      *> of a BY REFERENCE argument has the argument's storage (14.2.3
      *> general rule 8), so the activating element sees the ADD.
      *> The values: ZONED puts 3 in the first digit of -12 (-3012) and
      *> leaves -11; BIN and FLT return the argument and add 1 to it;
      *> the overriding methods return twice the argument and subtract 1
      *> from it.
      *> Each line can fail: a parameter that crosses as characters in
      *> one group and as a number in another makes the class implement
      *> nothing, or the override override nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8490MTH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IMPL AS "P8490-Impl"
           CLASS P8490OVR
           INTERFACE FORMS AS "P8490-Forms".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I OBJECT REFERENCE FORMS.
       01 C OBJECT REFERENCE IMPL.
       01 ZA PIC S9(4).
       01 ZR PIC S9(4).
       01 BA PIC S9(4) COMP.
       01 BR PIC S9(4) PACKED-DECIMAL.
       01 FA FLOAT-LONG.
       01 FR FLOAT-SHORT.
       01 E1 PIC -(4)9.
       01 E2 PIC -(4)9.
       01 G1 PIC -9.9.
       01 G2 PIC -9.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE IMPL "New" RETURNING C
           DISPLAY "THE CLASS"
           PERFORM BY-CLASS
           SET I TO C
           DISPLAY "THE INTERFACE"
           PERFORM BY-INTERFACE
           INVOKE P8490OVR "New" RETURNING C
           DISPLAY "THE OVERRIDE"
           PERFORM BY-CLASS
           SET I TO C
           DISPLAY "ITS INTERFACE"
           PERFORM BY-INTERFACE
           STOP RUN.
       BY-CLASS.
           PERFORM SET-UP
           INVOKE C "ZONED" USING ZA RETURNING ZR
           INVOKE C "BIN" USING BA RETURNING BR
           INVOKE C "FLT" USING FA RETURNING FR
           PERFORM SHOW.
       BY-INTERFACE.
           PERFORM SET-UP
           INVOKE I "ZONED" USING ZA RETURNING ZR
           INVOKE I "BIN" USING BA RETURNING BR
           INVOKE I "FLT" USING FA RETURNING FR
           PERFORM SHOW.
       SET-UP.
           MOVE -12 TO ZA
           MOVE -34 TO BA
           MOVE -2.5 TO FA.
       SHOW.
           MOVE ZR TO E1 MOVE ZA TO E2
           DISPLAY "ZONED " E1 " " E2
           MOVE BR TO E1 MOVE BA TO E2
           DISPLAY "BIN   " E1 " " E2
           MOVE FR TO G1 MOVE FA TO G2
           DISPLAY "FLT   " G1 " " G2.
       END PROGRAM P8490MTH.

       IDENTIFICATION DIVISION.
       CLASS-ID. P8490OVR INHERITS FROM IMPL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IMPL AS "P8490-Impl".
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ZONED OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       01 R PIC S9(4).
       PROCEDURE DIVISION USING A RETURNING R.
           COMPUTE R = A * 2
           SUBTRACT 1 FROM A.
       END METHOD ZONED.
       METHOD-ID. BIN OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP.
       01 R PIC S9(4) PACKED-DECIMAL.
       PROCEDURE DIVISION USING A RETURNING R.
           COMPUTE R = A * 2
           SUBTRACT 1 FROM A.
       END METHOD BIN.
       METHOD-ID. FLT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A FLOAT-LONG.
       01 R FLOAT-SHORT.
       PROCEDURE DIVISION USING A RETURNING R.
           COMPUTE R = A * 2
           SUBTRACT 1 FROM A.
       END METHOD FLT.
       END OBJECT.
       END CLASS P8490OVR.
