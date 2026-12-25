*>--- conformance-case
*> id: pb7724-invoke-zero-length-method-name
*> rules: [SR-14.9.23.3-2, 2014-SR-14.9.22.2-2]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb7724-invoke-zero-length-method-name-control
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724IV.
      *> COBOL-2002's INVOKE has no rule against a zero-length literal-1 (14.8.22.2 SR2); the
      *> literal's own rule forbids it: an alphanumeric literal's length "shall be greater than
      *> zero" (8.3.1.2.1.2 SR1).  The refusal cites the rule of the edition in force
      *> (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           IF O NOT = NULL
               INVOKE O ""  *> <<
           END-IF.
           STOP RUN.
