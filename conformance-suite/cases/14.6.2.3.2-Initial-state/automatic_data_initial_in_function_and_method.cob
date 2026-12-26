      *>--- conformance-case
      *> id: automatic_data_initial_in_function_and_method
      *> rules: [GR-14.6.2.3.2-p1, GR-14.6.2.3.3-p1,
      *>    2002-GR-14.5.2.1.2-p1, 2014-GR-14.6.2.1.2-p1,
      *>    GR-14.6.2.3.1-p1, GR-14.6.2.3.2-1, 2002-GR-14.5.2.1.2.1-p1,
      *>    2014-GR-14.6.2.1.2.1-p1, 2002-GR-8.6.3-p4,
      *>    2014-GR-8.6.3-p4, GR-8.6.4-p4, GR-8.6.4-p6,
      *>    2002-GR-14.5.2.1.2.1-1, 2014-GR-14.6.2.1.2.1-1,
      *>    2002-GR-14.5.2.1.2.2-p1, 2014-GR-14.6.2.1.2.2-p1,
      *>    2002-GR-8.6.5-p5,
      *>    2014-GR-8.6.5-p5,
      *>    GR-8.6.6-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:14.6.2.3.2 p1 (GR-14.6.2.3.2-p1):
      *> "Automatic data and initial data is placed in the initial state
      *> every time the function, method, or program in which it is
      *> described is activated."
      *> ISO/IEC 1989:2023 §2023:14.6.2.3.3 p1 (GR-14.6.2.3.3-p1):
      *> "Static and external data are the only data that are in the
      *> last-used state. External data is always in the last-used state
      *> except when the run unit is activated. Static data is in the
      *> last-used state except when it is in the initial state as
      *> defined above."
      *> A function and a method activated twice: automatic data is
      *> initial each time and static data keeps its last value.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. AUTOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "INIT".
       LOCAL-STORAGE SECTION.
       01 LS-X PIC X(4) VALUE "INIT".
       LINKAGE SECTION.
       01 R PIC X(9).
       PROCEDURE DIVISION RETURNING R.
       P1.
           STRING WS-X " " LS-X DELIMITED BY SIZE INTO R
           MOVE "USED" TO WS-X LS-X
           GOBACK.
       END FUNCTION AUTOF.
       IDENTIFICATION DIVISION.
       CLASS-ID. AUTOC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS-X PIC X(4) VALUE "INIT".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "M " LS-X
           MOVE "USED" TO LS-X
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS AUTOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUTOP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION AUTOF
           CLASS AUTOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE AUTOC.
       01 W PIC X(9).
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION AUTOF TO W
           DISPLAY "F " W
           MOVE FUNCTION AUTOF TO W
           DISPLAY "F " W
           INVOKE AUTOC "NEW" RETURNING O
           INVOKE O "M"
           INVOKE O "M"
           STOP RUN.
       END PROGRAM AUTOP.
