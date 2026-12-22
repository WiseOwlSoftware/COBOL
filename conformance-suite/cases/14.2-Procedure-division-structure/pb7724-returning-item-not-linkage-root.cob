*>--- conformance-case
*> id: pb7724-returning-item-not-linkage-root
*> rules: [SR-14.2.2-1]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724RT.
      *> 14.2.2 SR1 (2002 14.1.2 SR1, 2014 14.2.2 SR1): the RETURNING item shall be a level 1
      *> or level 77 entry of the linkage section.  W is in working-storage.
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION RETURNING W.
       MAIN.
           GOBACK.
