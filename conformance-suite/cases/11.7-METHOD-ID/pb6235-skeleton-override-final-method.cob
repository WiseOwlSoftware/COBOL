      *>--- conformance-case
      *> id: pb6235-skeleton-override-final-method
      *> rules: [SR-11.7.3-3, GR-11.7.1-p1, 2014-SR-11.7.2-3,
      *>    2014-GR-11.7.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6235 - ISO/IEC 1989:2023 section 11.7.3 SR3, second
      *> sentence: "The method in the superclass shall not be defined
      *> with the FINAL clause."  P6235BB writes SAY IS FINAL; the
      *> parameterized, unexpanded P6235BS (USING T) inherits from it
      *> and writes SAY OVERRIDE, so SAY is overridden though it is FINAL
      *> (COBOL0839), as it is in a class with no USING clause.
      *>   cite.py: OK  11.7.3 SR3  (Syntax rules)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235BM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6235BM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235BB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY IS FINAL.
       PROCEDURE DIVISION.
           DISPLAY "BASE".
       END METHOD SAY.
       END OBJECT.
       END CLASS P6235BB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235BS INHERITS FROM P6235BB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6235BB
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "SKELETON".
       END METHOD SAY.
       END OBJECT.
       END CLASS P6235BS.
