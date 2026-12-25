      *>--- conformance-case
      *> id: names_of_an_object_definition_are_global
      *> rules: [GR-8.4.6.2.2-p1, 2014-GR-8.4.5.1.1-p1,
      *>    2014-GR-8.3.1.1.1-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.4.5.1.1 (§2023:8.4.6.2.2): "A constant-name,
      *> data-name, file-name, or type-name declared in a source
      *> element for an object definition, whether factory or
      *> instance, is a global name."
      *> The data division of each method describes none of the names
      *> of the object definition that contains it. SHOW writes the
      *> data item OD, a record of the type OT to the file OF1 and
      *> reads it back; FSHOW writes the data item of the factory
      *> definition.
      *> Fails if a method does not know one of the names.
      *> §2014:8.3.1.1.1 p2 lists the types of user-defined words. OK1
      *> is a constant-name, OF1 a file-name, OR1 a record-name and OT a
      *> type-name: the program declares each.
       IDENTIFICATION DIVISION.
       CLASS-ID. OBJNAM INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FD1 PIC X(12) VALUE "FACTORY DATA".
       PROCEDURE DIVISION.
       METHOD-ID. FSHOW.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY FD1.
       END METHOD FSHOW.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OF1 ASSIGN TO "OBJNAM.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  OF1.
       01  OR1 PIC X(9).
       WORKING-STORAGE SECTION.
       01  OK1 CONSTANT AS "CONSTANT".
       01  OD PIC X(11) VALUE "OBJECT DATA".
       01  OT TYPEDEF.
           05  OTA PIC X(4).
           05  OTB PIC X(5).
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T TYPE OT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY OK1
           DISPLAY OD
           MOVE "FILE" TO OTA OF T
           MOVE " DATA" TO OTB OF T
           OPEN OUTPUT OF1
           WRITE OR1 FROM T
           CLOSE OF1
           MOVE SPACES TO T
           OPEN INPUT OF1
           READ OF1 INTO T
               AT END DISPLAY "NO RECORD"
           END-READ
           CLOSE OF1
           DISPLAY OTA OF T OTB OF T.
       END METHOD SHOW.
       END OBJECT.
       END CLASS OBJNAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJNAMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OBJNAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE OBJNAM.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE OBJNAM "FSHOW"
           INVOKE OBJNAM "NEW" RETURNING O
           INVOKE O "SHOW"
           STOP RUN.
       END PROGRAM OBJNAMP.
