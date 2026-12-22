      *>--- conformance-case
      *> id: inherited_data_name_not_visible
      *> rules: [GR-9.3.9-p2, SR-9.3.9-p5]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.3.9 p2 (GR-9.3.9-p2): "The inherited
      *> data definitions define data for every instance object of the
      *> subclass and for its factory object. Each instance object has
      *> its own copy of inherited data, distinct from the copy
      *> belonging to an instance object of an inherited class."
      *> ISO/IEC 1989:2023 §2023:9.3.9 p5 (SR-9.3.9-p5): "User-defined
      *> words in an inherited class are not visible in the subclass.
      *> Any such word may be used as any type of user-defined word in
      *> the subclass definition."
      *> The one violation is DISPLAY SHARED-WORD in method B1, which
      *> refers to a data-name of the superclass.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12VM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12VB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S12VB.
       PROCEDURE DIVISION.
           INVOKE S12VB "NEW" RETURNING O.
           INVOKE O "A1".
           INVOKE O "B1".
           STOP RUN.
       END PROGRAM S12VM.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12VA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-WORD PIC X(5) VALUE "ALPHA".
       PROCEDURE DIVISION.
       METHOD-ID. A1.
       PROCEDURE DIVISION.
           DISPLAY SHARED-WORD.
       END METHOD A1.
       END OBJECT.
       END CLASS S12VA.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12VB INHERITS FROM S12VA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12VA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. B1.
       PROCEDURE DIVISION.
           DISPLAY SHARED-WORD.
       END METHOD B1.
       END OBJECT.
       END CLASS S12VB.
