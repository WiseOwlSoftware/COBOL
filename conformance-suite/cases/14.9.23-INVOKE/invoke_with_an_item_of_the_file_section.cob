      *>--- conformance-case
      *> id: invoke_with_an_item_of_the_file_section
      *> rules: [SR-14.9.23.3-9, 2014-SR-14.9.22.2-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR9 (§2014:14.9.22.2 SR9 the same):
      *> "Identifier-3 shall be an address-identifier or shall reference
      *> a data item defined in the file, working-storage,
      *> local-storage, or linkage section."
      *> The argument is REC-B, an item of the record of IVF. The method
      *> shows it and changes it (§2023:14.2.3 GR8: a parameter passed
      *> by reference), and the changed record is written and read back.
      *> Fails if an item of the file section is refused as an argument.
       IDENTIFICATION DIVISION.
       CLASS-ID. IVFC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY "GOT " P
           MOVE "NEW" TO P
           GOBACK.
       END METHOD TAKE.
       END FACTORY.
       END CLASS IVFC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IVFC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IVF ASSIGN TO "ivfm.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IVF.
       01  REC.
           05  REC-A PIC X(3).
           05  REC-B PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IVF
           MOVE "ONEOLD" TO REC
           INVOKE IVFC "TAKE" USING BY REFERENCE REC-B
           WRITE REC
           CLOSE IVF
           OPEN INPUT IVF
           READ IVF AT END DISPLAY "END" END-READ
           DISPLAY REC
           CLOSE IVF
           STOP RUN.
       END PROGRAM IVFM.
