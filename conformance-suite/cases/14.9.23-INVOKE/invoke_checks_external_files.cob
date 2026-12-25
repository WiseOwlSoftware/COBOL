      *>--- conformance-case
      *> id: invoke_checks_external_files
      *> rules: [GR-14.9.23.4-7]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.4 GR7 d: external items are checked, and if a
      *> rule is violated "the method invocation is not successful".
      *> Checking is on in the program and in the class, before the
      *> environment division (§2023:14.8.4.1).
      *> The linage data item of PRF is LN1 in the program and LN2 in
      *> the class INVEXDC, two external data items (§2023:14.8.4.2).
      *> EC-EXTERNAL-DATA-MISMATCH is set to exist and the method is not
      *> executed. (File control entries that differ are left out: a
      *> compiler may refuse them where they stand in one compilation
      *> group.)
       >>TURN EC-EXTERNAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVEXF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVEXDC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "invexp.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  PRF IS EXTERNAL LINAGE IS LN1 LINES.
       01  PRF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  LN1 PIC 99 IS EXTERNAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-EXTERNAL.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INVOKE INVEXDC "SHOW"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM INVEXF.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVEXDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "invexp.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  PRF IS EXTERNAL LINAGE IS LN2 LINES.
       01  PRF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  LN2 PIC 99 IS EXTERNAL.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "METHOD OF INVEXDC".
       END METHOD SHOW.
       END FACTORY.
       END CLASS INVEXDC.
