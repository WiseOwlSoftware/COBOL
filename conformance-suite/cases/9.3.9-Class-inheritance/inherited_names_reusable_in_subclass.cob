      *>--- conformance-case
      *> id: inherited_names_reusable_in_subclass
      *> rules: [SR-9.3.9-p5, 2002-SR-9.3.9-p5, 2014-SR-9.3.9-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.3.9 p5 (SR-9.3.9-p5): "User-defined
      *> words in an inherited class are not visible in the subclass.
      *> Any such word may be used as any type of user-defined word in
      *> the subclass definition."
      *> A data-name of the superclass is not visible in the subclass,
      *> so the subclass may use the word for a paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12WM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12WB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S12WB.
       PROCEDURE DIVISION.
           INVOKE S12WB "NEW" RETURNING O.
           INVOKE O "A1".
           INVOKE O "B1".
           STOP RUN.
       END PROGRAM S12WM.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12WA INHERITS FROM BASE.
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
       END CLASS S12WA.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12WB INHERITS FROM S12WA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12WA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. B1.
       PROCEDURE DIVISION.
           PERFORM SHARED-WORD.
           GOBACK.
       SHARED-WORD.
           DISPLAY "PARA".
       END METHOD B1.
       END OBJECT.
       END CLASS S12WB.
