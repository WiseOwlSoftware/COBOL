      *>--- conformance-case
      *> id: set-class-later-receiver-of-a-subclass-control
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-class-later-receiver-of-a-subclass: the second
      *> receiver is of the class of the sender too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCLMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SCLB
           CLASS SCLD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE SCLB.
       01 B2 USAGE OBJECT REFERENCE SCLB.
       01 D USAGE OBJECT REFERENCE SCLB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SCLB "NEW" RETURNING B2.
           SET B D TO B2.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SCLMAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. SCLB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BASE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS SCLB.

       IDENTIFICATION DIVISION.
       CLASS-ID. SCLD INHERITS FROM SCLB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SCLB.
       END CLASS SCLD.
