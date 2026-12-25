      *>--- conformance-case
      *> id: g2rai03_raise_super_control
      *> rules: [2002-SR-14.8.28.2-2, 2014-SR-14.9.28.2-2,
      *>    SR-14.9.29.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2rai03_raise_super: the marked RAISE names SELF,
      *> the predefined object reference that §2002:14.8.28.2 SR2 does
      *> not exclude. SELF is never null, so it is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RAI03C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2RXSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OA USAGE OBJECT REFERENCE G2RXSC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2RXSC "NEW" RETURNING OA
           INVOKE OA "M1"
           STOP RUN.
       END PROGRAM G2RAI03C.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2RXSC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           IF SELF = NULL
<<             RAISE SELF
           END-IF
           DISPLAY "M1"
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS G2RXSC.
