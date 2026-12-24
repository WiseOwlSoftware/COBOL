      *>--- conformance-case
      *> id: null_object_reference
      *> rules: [2002-FMT-8.4.2.7.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.7: the word NULL is an object reference that
      *> never references an object. It is compared with a new
      *> object reference, whose initial value is null, then with
      *> one that references an object, and is the sending operand
      *> of a SET.
      *> Lines: NULL AT FIRST; REFERENCES AN OBJECT after the NEW;
      *> NULL AGAIN after SET O TO NULL.
      *> Fails if NULL is refused in a relation or in SET, or if it
      *> equals a reference to an object.
       IDENTIFICATION DIVISION.
       CLASS-ID. NULCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS NULCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULREF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS NULCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE NULCLS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF O = NULL
               DISPLAY "NULL AT FIRST"
           ELSE
               DISPLAY "WRONG: NULL AT FIRST"
           END-IF
           INVOKE NULCLS "NEW" RETURNING O
           IF O NOT = NULL
               DISPLAY "REFERENCES AN OBJECT"
           ELSE
               DISPLAY "WRONG: REFERENCES AN OBJECT"
           END-IF
           SET O TO NULL
           IF NULL = O
               DISPLAY "NULL AGAIN"
           ELSE
               DISPLAY "WRONG: NULL AGAIN"
           END-IF
           STOP RUN.
       END PROGRAM NULREF.
