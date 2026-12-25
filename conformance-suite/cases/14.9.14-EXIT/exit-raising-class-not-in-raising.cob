      *>--- conformance-case
      *> id: exit-raising-class-not-in-raising
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5, 2014-SR-14.9.17.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-raising-class-not-in-raising-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR5 (§2014:14.9.13.2 SR5, §2002:14.8.13.2 SR5):
      *> identifier-1's class, or a superclass of it, shall be specified
      *> in the RAISING phrase of the procedure division header. O is of
      *> EXCLB and the phrase names EXCLA, which is no superclass of it.
      *> The control raises an object of EXCLA. Fails if the marked line
      *> is accepted in silence. The statement is written over several
      *> lines so that the marked line holds the operand alone: the
      *> archaic EXIT PROGRAM of 2023 stands on another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRCNR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLA
           CLASS EXCLB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 E USAGE OBJECT REFERENCE EXCLA.
       01 O USAGE OBJECT REFERENCE EXCLB.
       PROCEDURE DIVISION RAISING EXCLA.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 O
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRCNR.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLA.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLB.
