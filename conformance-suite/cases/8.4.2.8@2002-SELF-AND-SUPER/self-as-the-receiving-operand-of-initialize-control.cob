      *>--- conformance-case
      *> id: self-as-the-receiving-operand-of-initialize-control
      *> rules: [2002-SR-8.4.2.8.2-2, 2014-SR-8.4.2.8.2-2, SR-8.4.3.8.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of self-as-the-receiving-operand-of-initialize:
      *> INITIALIZE names the object reference O, which refers to the
      *> object before and holds null after it.
       IDENTIFICATION DIVISION.
       CLASS-ID. SELFINICC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. USEIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       USE-P.
           SET O TO SELF
           INITIALIZE O
           IF O = SELF
               DISPLAY "STILL SELF"
           ELSE
               DISPLAY "NULL"
           END-IF
           GOBACK.
       END METHOD USEIT.
       END OBJECT.
       END CLASS SELFINICC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELFINIC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SELFINICC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE SELFINICC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SELFINICC "NEW" RETURNING X
           INVOKE X "USEIT"
           STOP RUN.
       END PROGRAM SELFINIC.
