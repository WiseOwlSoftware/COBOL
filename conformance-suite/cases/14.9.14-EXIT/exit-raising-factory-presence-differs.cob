      *>--- conformance-case
      *> id: exit-raising-factory-presence-differs
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5, 2014-SR-14.9.17.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-raising-factory-presence-differs-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR5 (§2014:14.9.13.2 SR5, §2002:14.8.13.2 SR5):
      *> "the presence or absence of the FACTORY phrase shall be the
      *> same" in identifier-1's description as in the RAISING phrase. F
      *> is FACTORY OF EXCLA and the phrase names EXCLA without FACTORY.
      *> The control's phrase has it. Fails if the marked line is
      *> accepted in silence. The statement is written over several
      *> lines so that the marked line holds the operand alone: the
      *> archaic EXIT PROGRAM of 2023 stands on another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRFPD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 F USAGE OBJECT REFERENCE FACTORY OF EXCLA.
       PROCEDURE DIVISION RAISING EXCLA.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 F
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRFPD.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLA.
