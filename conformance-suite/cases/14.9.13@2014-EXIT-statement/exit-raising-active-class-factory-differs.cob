      *>--- conformance-case
      *> id: exit-raising-active-class-factory-differs
      *> rules: [2014-SR-14.9.13.2-5]
      *> flag: {kind: syntax, at: [2014]}
      *> control: exit-raising-active-class-factory-differs-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR5: with ACTIVE-CLASS, the presence or absence
      *> of the FACTORY phrase shall be the same in identifier-1's
      *> description as in the RAISING phrase. X has none and the phrase
      *> has FACTORY OF. The control's phrase has none. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXACF INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS EXACF
           CLASS EXACFO.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING FACTORY OF EXACF.
       M-P.
           SET X TO SELF.
           IF W = "Y"
<<             EXIT METHOD RAISING X
           END-IF.
           DISPLAY "IN M1".
       END METHOD M1.
       END OBJECT.
       END CLASS EXACF.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXACFO INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXACFO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXACFD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXACF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE EXACF.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE EXACF "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM EXACFD.
