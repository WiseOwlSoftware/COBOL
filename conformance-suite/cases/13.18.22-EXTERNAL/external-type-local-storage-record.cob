*>--- conformance-case
*> id: external-type-local-storage-record
*> rules: [SR-13.18.22.3-1, GR-13.18.22.4-3]
*> source-format: free
*> portable: unverified
*>---
      *> 13.18.22.4 GR3: records described by an external type "are also external and subject to the same rules";
      *> SR1 admits EXTERNAL "in level 1 data description entries in the working-storage section", not in local-storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B TYPEDEF EXTERNAL PIC X.
       LOCAL-STORAGE SECTION.
       01 C TYPE B.
       PROCEDURE DIVISION.
           STOP RUN.
