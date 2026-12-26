      *>--- conformance-case
      *> id: invoke_working_storage_item_by_content
      *> rules: [2002-SR-14.8.22.2-10, 2014-SR-14.9.22.2-10,
      *>    SR-14.9.23.3-10, 2002-SR-14.8.22.2-15,
      *>    2014-SR-14.9.22.2-15, SR-14.9.23.3-15, 2002-GR-14.1.3-9,
      *>    2014-GR-14.2.3-9, GR-14.2.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of the two tests
      *> invoke-factory-working-storage-item-by-reference and
      *> invoke-instance-working-storage-item-by-reference.
      *> §2023:14.9.23.3 SR10 is a rule of identifier-3, the argument
      *> passed by reference. The same items are passed by content: the
      *> method receives the content, and what it moves to its parameter
      *> does not reach the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVWSI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVWSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE INVWSIC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE INVWSIC "NEW" RETURNING O
           INVOKE O "RUN-O"
           INVOKE INVWSIC "RUN-F"
           STOP RUN.
       END PROGRAM INVWSI.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVWSIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FD1 PIC X(3) VALUE "fac".
       PROCEDURE DIVISION.
       METHOD-ID. RUN-F.
       PROCEDURE DIVISION.
           INVOKE SELF "CHANGE" USING BY CONTENT FD1
           DISPLAY FD1.
       END METHOD RUN-F.
       METHOD-ID. CHANGE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "CHANGE " L
           MOVE "new" TO L.
       END METHOD CHANGE.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OD1 PIC X(3) VALUE "obj".
       PROCEDURE DIVISION.
       METHOD-ID. RUN-O.
       PROCEDURE DIVISION.
           INVOKE SELF "CHANGE" USING BY CONTENT OD1
           DISPLAY OD1.
       END METHOD RUN-O.
       METHOD-ID. CHANGE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "CHANGE " L
           MOVE "new" TO L.
       END METHOD CHANGE.
       END OBJECT.
       END CLASS INVWSIC.
