      *>--- conformance-case
      *> id: exit-raising-class-under-factory-header
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5, 2014-SR-14.9.17.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-raising-factory-presence-differs-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR5 (§2014:14.9.13.2 SR5, §2002:14.8.13.2 SR5):
      *> "the presence or absence of the FACTORY phrase shall be the
      *> same" in identifier-1's description as in the RAISING phrase. F
      *> is a reference to an object of EXCLB, and the phrase names
      *> FACTORY OF EXCLB. In the control F is FACTORY OF its class too.
      *> Fails if the marked line is accepted in silence. The statement
      *> is written over several lines so that the marked line holds the
      *> operand alone: the archaic EXIT PROGRAM of 2023 stands on
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRCFH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 F USAGE OBJECT REFERENCE EXCLB.
       PROCEDURE DIVISION RAISING FACTORY OF EXCLB.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 F
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRCFH.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLB.
