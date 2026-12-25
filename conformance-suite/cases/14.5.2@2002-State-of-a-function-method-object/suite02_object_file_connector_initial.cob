      *>--- conformance-case
      *> id: suite02_object_file_connector_initial
      *> rules: [2002-GR-14.5.2.2-p1, 2014-GR-14.6.2.2-p1,
      *>    GR-14.6.2.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.2 p1: "The initial state of an object is the state of
      *> the object immediately after it is created. Internal data,
      *> internal file connectors, ... are initialized in the same manner
      *> as when data in a function, method, or program is placed in the
      *> initial state".
      *> The file does not exist and is OPTIONAL: OPEN INPUT gives 05 and
      *> the first READ the at end condition, 10. The first object leaves
      *> its file open. The second object's file connector is in its
      *> initial state, not open, so OPEN gives 05 again; a connector that
      *> held the first object's state would give 41. OPENED is internal
      *> data: the second object counts from 0 again.
       IDENTIFICATION DIVISION.
       CLASS-ID. S02OFCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F ASSIGN TO "S02OFC.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 OPENED PIC 9 VALUE 0.
       01 OPENED-X REDEFINES OPENED PIC X.
       PROCEDURE DIVISION.
       METHOD-ID. OPEN-IT.
       PROCEDURE DIVISION.
       M-1.
           OPEN INPUT F
           ADD 1 TO OPENED
           DISPLAY "OPEN " FS " COUNT " OPENED-X.
       END METHOD OPEN-IT.
       METHOD-ID. READ-IT.
       PROCEDURE DIVISION.
       M-1.
           READ F AT END DISPLAY "READ " FS END-READ.
       END METHOD READ-IT.
       END OBJECT.
       END CLASS S02OFCC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02OFCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02OFCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE S02OFCC.
       01 O2 USAGE OBJECT REFERENCE S02OFCC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S02OFCC "NEW" RETURNING O1
           INVOKE O1 "OPEN-IT"
           INVOKE O1 "READ-IT"
           INVOKE S02OFCC "NEW" RETURNING O2
           INVOKE O2 "OPEN-IT"
           INVOKE O2 "READ-IT"
           STOP RUN.
       END PROGRAM S02OFCM.
