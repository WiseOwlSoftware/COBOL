      *>--- conformance-case
      *> id: cursor_and_crt_status_in_an_object
      *> rules: [SR-12.3.7.3-2, 2014-SR-12.3.6.2-2,
      *>    2014-FMT-12.3.6.1, FMT-12.3.7.2]
      *> accept: {from: 2014}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR2: "In a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses." The same rule stands in
      *> §2014:12.3.6.2. The instance definition has both clauses;
      *> SR-12_3_7_3-2 has them in a factory definition.
      *> The word IS is not underlined in either clause of the format
      *> (§2023:12.3.7.2), so it is left out here. No ACCEPT statement
      *> is executed: the two items keep their initial values.
      *> Fails if the clauses are refused in an instance definition, or
      *> if IS is asked for in one of them.
       IDENTIFICATION DIVISION.
       CLASS-ID. CRTOBJ INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS CRT-ST
           CURSOR CUR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CUR-POS PIC 9(6) VALUE 001205.
       01 CRT-ST  PIC X(4) VALUE "ABCD".
       01 CUR-TXT PIC X(6).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       PROCEDURE DIVISION.
           MOVE CUR-POS TO CUR-TXT
           DISPLAY "[" CUR-TXT "][" CRT-ST "]"
           GOBACK.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS CRTOBJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTOBJM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CRTOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CRTOBJ.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CRTOBJ "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWIT"
           STOP RUN.
       END PROGRAM CRTOBJM.
