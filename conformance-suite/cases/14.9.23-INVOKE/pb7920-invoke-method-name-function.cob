      *>--- conformance-case
      *> id: pb7920-invoke-method-name-function
      *> rules: [SR-14.9.23.3-8, GR-15.2-p1, GR-13.18.60.4-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.23.3 SR8 (§2002:14.8.22.2 SR8): "Identifier-2
      *> shall reference an alphanumeric or national data item." A
      *> function "may be used anywhere a sending data item of that
      *> class and category may be specified" (§2023:15.2), so
      *> UPPER-CASE names the method as the data item M does. Each
      *> INVOKE runs SHOW once.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7920KB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW.
       END FACTORY.
       END CLASS PB7920KB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920MB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7920KB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U USAGE OBJECT REFERENCE.
       01  M PIC X(4) VALUE "SHOW".
       PROCEDURE DIVISION.
           SET U TO PB7920KB
           INVOKE U M
           INVOKE U FUNCTION UPPER-CASE("show")
           STOP RUN.
       END PROGRAM PB7920MB.
