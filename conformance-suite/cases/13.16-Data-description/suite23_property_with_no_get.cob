      *>--- conformance-case
      *> id: suite23_property_with_no_get
      *> rules: [FMT-13.16.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.16.2: PROPERTY WITH NO GET, which gives the
      *> property a set method only. The program sets the property
      *> and a method of the class shows the item. A compiler that
      *> refuses the phrase fails.
       IDENTIFICATION DIVISION.
       CLASS-ID. S23PNC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P-CODE PIC X(3) VALUE "OLD" PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW-CODE.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY P-CODE.
       END METHOD SHOW-CODE.
       END OBJECT.
       END CLASS S23PNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PNG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S23PNC
           PROPERTY P-CODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE S23PNC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S23PNC "New" RETURNING O
           INVOKE O "SHOW-CODE"
           MOVE "NEW" TO P-CODE OF O
           INVOKE O "SHOW-CODE"
           STOP RUN.
       END PROGRAM S23PNG.
