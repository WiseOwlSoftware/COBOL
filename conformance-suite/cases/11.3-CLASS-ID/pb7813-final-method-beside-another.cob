      *>--- conformance-case
      *> id: pb7813-final-method-beside-another
      *> rules: [2014-SR-11.3.2-6, SR-11.3.3-6]
      *> source-format: fixed
      *>---
      *> kb/Work PB7813 - Q6B inherits Q6A, whose M is FINAL with a
      *> PIC X(4) formal, and declares its own M with a group
      *> formal, which is legal
      *> (pb7813_final_method_of_other_signature). Q6C inherits
      *> Q6B, so it inherits both: "If two or more different
      *> methods with the same name are inherited, none of them may
      *> be specified with the FINAL clause". At COBOL-2002 Q6B
      *> itself is refused, by the name.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6A INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M IS FINAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q6A.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6B INHERITS Q6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "B-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q6B.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6C INHERITS Q6B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6B.
       END CLASS Q6C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ6C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE Q6C.
       PROCEDURE DIVISION.
           INVOKE Q6C "NEW" RETURNING O
           STOP RUN.
       END PROGRAM PBQ6C.
