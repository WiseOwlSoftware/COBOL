      *>--- conformance-case
      *> id: object_file_closed_at_termination
      *> rules: [GR-14.6.11-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> output-file: {name: OBJFILE.DAT, expected: object_file_closed_at_termination.dat}
      *> portable: unverified
      *>---
      *> §2023:14.6.11 2): "An implicit CLOSE statement without any
      *> phrases is executed for each file that is in the open mode."
      *> The file belongs to an object that still exists when STOP RUN
      *> executes, and no CLOSE statement is executed: the file must
      *> hold both records afterwards (14.6.11, NOTE: "Any open files
      *> in an object are closed before the object is destroyed").
      *> Fails if the file of an object is left without its CLOSE and
      *> a record is lost.
       IDENTIFICATION DIVISION.
       CLASS-ID. OBJFILE INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OBJ-FILE ASSIGN TO "OBJFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OBJ-FILE.
       01  OBJ-REC  PIC X(8).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OPEN-IT.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT OBJ-FILE
           GOBACK.
       END METHOD OPEN-IT.
       IDENTIFICATION DIVISION.
       METHOD-ID. PUT-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X        PIC X(8).
       PROCEDURE DIVISION USING X.
       P1.
           MOVE X TO OBJ-REC
           WRITE OBJ-REC
           GOBACK.
       END METHOD PUT-IT.
       END OBJECT.
       END CLASS OBJFILE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJFILEP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OBJFILE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE OBJFILE.
       PROCEDURE DIVISION.
       P1.
           INVOKE OBJFILE "NEW" RETURNING O
           INVOKE O "OPEN-IT"
           INVOKE O "PUT-IT" USING BY CONTENT "OBJECT-1"
           INVOKE O "PUT-IT" USING BY CONTENT "OBJECT-2"
           DISPLAY "STOPPING WITH FILE OPEN"
           STOP RUN.
       END PROGRAM OBJFILEP.
