      *>--- conformance-case
      *> id: pb6236-skeleton-override-signature-mismatch
      *> rules: [SR-11.7.3-9, 2014-SR-11.7.2-9, 2002-SR-11.6.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb6236-skeleton-override-signature-mismatch-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB6236 - ISO/IEC 1989:2023 section 11.7.3 SR9: when the
      *> method-name is the same as a method-name inherited or
      *> implemented by the containing definition, the parameter
      *> declarations, returning item and exceptions on the procedure
      *> division header "shall obey the rules of conformance according
      *> to 9.3.8.2.3".
      *>   cite.py: OK  11.7.3 SR9  (Syntax rules)
      *> P6236BB defines PUT USING a PIC 9(4) item.  The parameterized,
      *> unexpanded P6236BS (USING T) overrides PUT with a PIC X(4)
      *> formal: rule 2 of 9.3.8.2.3 asks the same data description for
      *> corresponding parameters, which no actual for T can change
      *> (COBOL0829), as in a class with no USING clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6236BM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6236BM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6236BB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "V".
       END METHOD PUT.
       END OBJECT.
       END CLASS P6236BB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6236BS INHERITS FROM P6236BB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6236BB
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. PUT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC X(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "V".
       END METHOD PUT.
       END OBJECT.
       END CLASS P6236BS.
