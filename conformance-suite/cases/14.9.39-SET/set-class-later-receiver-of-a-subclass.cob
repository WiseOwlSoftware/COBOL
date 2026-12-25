      *>--- conformance-case
      *> id: set-class-later-receiver-of-a-subclass
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-class-later-receiver-of-a-subclass-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR12 a) 2.: the class of the sender "shall
      *> reference the same class or a subclass of the class specified in
      *> the description of the data item referenced by identifier-3",
      *> and format 5 repeats identifier-3. The first receiver B is of
      *> the class of the sender B2; the second, D, is of its subclass.
      *> Fails if only the first receiver is checked.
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
       01 D USAGE OBJECT REFERENCE SCLD.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SCLB "NEW" RETURNING B2.
<<         SET B D TO B2.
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
