      *>--- conformance-case
      *> id: pb7920-invoke-method-name-numeric-function
      *> rules: [SR-14.9.23.3-8, 2002-SR-14.8.22.2-8]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7920-invoke-method-name-function. ISO
      *> §2023:14.9.23.3 SR8: "Identifier-2 shall reference an
      *> alphanumeric or national data item." FUNCTION ABS references
      *> a numeric one.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7920KC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW.
       END FACTORY.
       END CLASS PB7920KC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920MC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7920KC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U USAGE OBJECT REFERENCE.
       01  M PIC X(4) VALUE "SHOW".
       PROCEDURE DIVISION.
           SET U TO PB7920KC
           INVOKE U FUNCTION ABS(1)
           STOP RUN.
       END PROGRAM PB7920MC.
