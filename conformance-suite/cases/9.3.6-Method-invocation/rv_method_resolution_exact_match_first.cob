      *>--- conformance-case
      *> id: rv_method_resolution_exact_match_first
      *> rules: [GR-9.3.6-p9]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 9.3.6: an exact match in an inherited class is
      *> taken before a match that is not exact, whichever superclass is
      *> first in the INHERITS phrase.
      *> 9.3.6 step 2 precedes step 4, and a group argument passed BY
      *> CONTENT is exact only for the group formal, an elementary one
      *> only for the elementary formal, whichever superclass is first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6P9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6C
           CLASS S6D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C USAGE OBJECT REFERENCE S6C.
       01 D USAGE OBJECT REFERENCE S6D.
       01 GG.
          05 G1 PIC X(4) VALUE "GRUP".
       01 EL PIC X(4) VALUE "ELEM".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S6C "NEW" RETURNING C.
           INVOKE S6D "NEW" RETURNING D.
           INVOKE C "M" USING BY CONTENT EL.
           INVOKE C "M" USING BY CONTENT GG.
           INVOKE D "M" USING BY CONTENT EL.
           INVOKE D "M" USING BY CONTENT GG.
           STOP RUN.
       END PROGRAM S6P9.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "A-ELEM".
       END METHOD M.
       END OBJECT.
       END CLASS S6A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "B-GROUP".
       END METHOD M.
       END OBJECT.
       END CLASS S6B.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6C INHERITS FROM S6A S6B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6A
           CLASS S6B.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6D INHERITS FROM S6B S6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6B
           CLASS S6A.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6D.
