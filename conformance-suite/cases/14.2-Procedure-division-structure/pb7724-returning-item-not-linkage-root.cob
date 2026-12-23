*>--- conformance-case
*> id: pb7724-returning-item-not-linkage-root
*> rules: [SR-14.2.2-5]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724RT.
      *> 14.2.2 SR5 (2002 14.1.2 SR5, 2014 14.2.2 SR5): "Data-name-2 shall be defined as a level 01
      *> entry or level 77 entry in the linkage section."  W is in working-storage.
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION RETURNING W.
       MAIN.
           GOBACK.
