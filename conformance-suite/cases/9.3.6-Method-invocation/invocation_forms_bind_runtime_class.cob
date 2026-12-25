      *>--- conformance-case
      *> id: invocation_forms_bind_runtime_class
      *> rules: [GR-9.3.6-p1, 2014-GR-9.3.6-p1, 2002-GR-9.3.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.3.6 p1 (GR-9.3.6-p1): "The procedural
      *> code in a method is executed by invoking the method either with
      *> an INVOKE statement, an inline method invocation, or a
      *> reference to an object property."
      *> A base-class reference holds a subclass object; the inline
      *> invocation and the object property must run the subclass
      *> methods. A binding by the static class prints the superclass
      *> results.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12ANI
           CLASS S12DOG
           PROPERTY Kind.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PET USAGE OBJECT REFERENCE S12ANI.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE S12DOG "NEW" RETURNING PET.
           INVOKE PET "SPEAK" RETURNING W.
           DISPLAY W.
           MOVE PET :: "SPEAK" TO W.
           DISPLAY W.
           MOVE Kind OF PET TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM S12P1.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12ANI INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "BEAST" TO R.
       END METHOD SPEAK.
       METHOD-ID. GET PROPERTY Kind.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ANY" TO R.
       END METHOD.
       END OBJECT.
       END CLASS S12ANI.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12DOG INHERITS FROM S12ANI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12ANI.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "WOOF" TO R.
       END METHOD SPEAK.
       METHOD-ID. GET PROPERTY Kind OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "DOG" TO R.
       END METHOD.
       END OBJECT.
       END CLASS S12DOG.
