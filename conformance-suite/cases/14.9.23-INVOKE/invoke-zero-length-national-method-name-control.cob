      *>--- conformance-case
      *> id: invoke-zero-length-national-method-name-control
      *> rules: [2014-SR-14.9.22.2-2, SR-14.9.23.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of invoke-zero-length-national-method-name:
      *> literal-1 has four national characters, the name of the
      *> method that is executed (§2023:14.9.23.3 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVZLNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVZLNKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE INVZLNKC.
       01  U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE INVZLNKC "NEW" RETURNING O
           SET U TO O
           INVOKE U N"SHOW"
           STOP RUN.
       END PROGRAM INVZLNK.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVZLNKC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "SHOW".
       END METHOD SHOW.
       END OBJECT.
       END CLASS INVZLNKC.
