      *>--- conformance-case
      *> id: suite14-invoke-factory-file-item
      *> rules: [2002-SR-14.8.22.2-10, 2014-SR-14.9.22.2-10,
      *>    SR-14.9.23.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_invoke_factory_file_item_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.2 SR10: "Identifier-3 shall not reference a data
      *> item defined in the file or working-storage section of a
      *> factory or instance object." FF-REC is a record in the file
      *> section of the factory object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WE88A330.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W14FFC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W14FFC "RUNIT"
           STOP RUN.
       END PROGRAM WE88A330.
       IDENTIFICATION DIVISION.
       CLASS-ID. W14FFC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FF ASSIGN TO "w14ff.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  FF.
       01  FF-REC PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  L-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AAAA" TO L-X
<<         INVOKE SELF "TAKE" USING BY REFERENCE FF-REC
           DISPLAY L-X.
       END METHOD RUNIT.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-X PIC X(4).
       PROCEDURE DIVISION USING LK-X.
       MAIN-P.
           MOVE "ZZZZ" TO LK-X.
       END METHOD TAKE.
       END FACTORY.
       END CLASS W14FFC.
