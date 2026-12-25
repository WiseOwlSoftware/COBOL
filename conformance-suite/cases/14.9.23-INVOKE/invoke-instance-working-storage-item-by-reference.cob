      *>--- conformance-case
      *> id: invoke-instance-working-storage-item-by-reference
      *> rules: [2002-SR-14.8.22.2-10, 2014-SR-14.9.22.2-10,
      *>    SR-14.9.23.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke_working_storage_item_by_content
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR10: "Identifier-3 shall not reference a data
      *> item defined in the file or working-storage section of a
      *> factory or instance object." The marked statement passes OD1 by
      *> reference, an item of the working-storage section of the
      *> instance object.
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
<<         INVOKE SELF "CHANGE" USING BY REFERENCE OD1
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
