      *>--- conformance-case
      *> id: suite14_invoke_factory_file_item_control
      *> rules: [2002-SR-14.8.22.2-10, 2014-SR-14.9.22.2-10,
      *>    SR-14.9.23.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of suite14-invoke-factory-file-item. §2014:14.9.22.2
      *> SR10 (§2002:14.8.22.2 SR10, §2023:14.9.23.3 SR10) excludes the
      *> items of the file and working-storage sections of a factory or
      *> instance object. L-X is in the local-storage section of the
      *> method, so it can be passed by reference, and the method
      *> invoked changes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4A91CCF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W14FFC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W14FFC "RUNIT"
           STOP RUN.
       END PROGRAM W4A91CCF.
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
           INVOKE SELF "TAKE" USING BY REFERENCE L-X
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
