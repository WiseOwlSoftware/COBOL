      *>--- conformance-case
      *> id: exit-raising-not-an-object-reference
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5, 2014-SR-14.9.17.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-raising-not-an-object-reference-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR5 (§2014:14.9.13.2 SR5, §2002:14.8.13.2 SR5):
      *> "Identifier-1 shall be an object reference". N is a numeric
      *> item. The control raises an object reference. Fails if the
      *> marked line is accepted in silence. The statement is written
      *> over several lines so that the marked line holds the operand
      *> alone: the archaic EXIT PROGRAM of 2023 stands on another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRNOR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 E USAGE OBJECT REFERENCE EXCLA.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION RAISING EXCLA.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 N
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRNOR.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLA.
