      *>--- conformance-case
      *> id: invoke_checks_the_file_control_entries_of_external_files
      *> rules: [GR-14.9.23.4-7]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> files: [INVXSAM.cbl, INVXOPT.cbl]
      *> compilations: ["INVXSAM.cbl update", "INVXOPT.cbl update",
      *>    "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.4 GR7 d: external items are checked, and if a rule
      *> is violated the method invocation is not successful.
      *> "All file control entries in the run unit that reference this
      *> file connector shall have" the same specifications
      *> (§2023:12.4.5.3 GR1), OPTIONAL among them. Each class is a
      *> compilation of its own. The entry of INVXSAM agrees with the
      *> one here, so its method is executed; that of INVXOPT says
      *> OPTIONAL, so EC-EXTERNAL-FILE-MISMATCH is set to exist and its
      *> method is not executed. Checking is on in the program and in
      *> the classes, before the environment division (§2023:14.8.4.1).
       >>TURN EC-EXTERNAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVXFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVXSAM
           CLASS INVXOPT.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "invxfm.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  PRF IS EXTERNAL.
       01  PRF-REC PIC X(4).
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
           INVOKE INVXSAM "SHOW"
           INVOKE INVXOPT "SHOW"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM INVXFM.
