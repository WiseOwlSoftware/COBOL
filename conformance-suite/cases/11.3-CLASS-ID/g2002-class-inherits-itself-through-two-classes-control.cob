      *>--- conformance-case
      *> id: g2002-class-inherits-itself-through-two-classes-control
      *> rules: [SR-11.3.3-4, 2014-SR-11.3.2-4, 2002-SR-11.2.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-class-inherits-itself-through-two-classes:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. CYCLABK INHERITS FROM CYCLBBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CYCLBBK.
       END CLASS CYCLABK.
       IDENTIFICATION DIVISION.
       CLASS-ID. CYCLBBK INHERITS FROM CYCLCBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CYCLCBK.
       END CLASS CYCLBBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. CYCLCBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CYCLABK.
       END CLASS CYCLCBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CYCLMBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM CYCLMBK.
