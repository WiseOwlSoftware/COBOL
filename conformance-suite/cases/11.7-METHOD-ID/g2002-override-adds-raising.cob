      *>--- conformance-case
      *> id: g2002-override-adds-raising
      *> rules: [SR-11.7.3-9, 2014-SR-11.7.2-9, 2002-SR-11.6.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-override-adds-raising-control
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR9 - "the parameter declarations, returning item,
      *> and exceptions that may be raised on the procedure division
      *> header shall obey the rules of conformance": the method PUTV of
      *> the subclass may raise EC-USER-X, and the header of the method
      *> PUTV that it overrides names no exception.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVRBSC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUTV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "BASE".
       END METHOD PUTV.
       END OBJECT.
       END CLASS OVRBSC.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVRSBC INHERITS FROM OVRBSC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVRBSC.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. PUTV OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       01 W PIC 9(4).
       PROCEDURE DIVISION USING V
           RAISING EC-USER-X.
           DISPLAY "SUB".
       END METHOD PUTV.
       END OBJECT.
       END CLASS OVRSBC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVRMNC.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM OVRMNC.
