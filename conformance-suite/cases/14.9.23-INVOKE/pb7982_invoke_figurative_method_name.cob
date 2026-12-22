      *>--- conformance-case
      *> id: pb7982_invoke_figurative_method_name
      *> rules: [SR-14.9.23.3-2, SR-8.4.3.4.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7982. Literal-1 of INVOKE and of an inline method
      *> invocation "shall be of class alphanumeric or national"
      *> (§2023:14.9.23.3 SR2). A figurative constant may stand for a
      *> literal (§2023:8.3.3.6.3 SR1) and represents an alphanumeric
      *> character value (§2023:8.3.3.6.4 GR1); ALL "M1" has the length
      *> of its literal (GR3c), so it names the method M1.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7982K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "M1".
           GOBACK.
       END METHOD M1.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
           GOBACK.
       END METHOD M2.
       END FACTORY.
       END CLASS PB7982K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7982K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB7982K ALL "M1".
           INVOKE PB7982K ALL N"M1".
           SET U TO PB7982K.
           INVOKE U ALL "M1".
           DISPLAY PB7982K :: ALL "M2".
           STOP RUN.
       END PROGRAM PB7982I.
