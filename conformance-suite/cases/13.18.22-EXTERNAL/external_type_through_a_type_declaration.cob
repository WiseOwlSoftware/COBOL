*>--- conformance-case
*> id: external_type_through_a_type_declaration
*> rules: [GR-13.18.22.4-3, GR-13.18.57.4-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> 13.18.57.4 GR1: "The effect of the TYPE clause is as though the data description identified by type-name-1
      *> had been coded in place of the TYPE clause"; the clauses it excludes do not include EXTERNAL.
      *> So D is itself an external type declaration, and 13.18.22.4 GR3 makes each C "also external": one record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF EXTERNAL.
          05 X PIC X(4).
       01 D TYPEDEF TYPE T.
       01 C TYPE D.
       PROCEDURE DIVISION.
           MOVE "abcd" TO C
           CALL "EXTTHRB"
           DISPLAY C
           STOP RUN.
       END PROGRAM EXTTHR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTHRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF EXTERNAL.
          05 X PIC X(4).
       01 D TYPEDEF TYPE T.
       01 C TYPE D.
       PROCEDURE DIVISION.
           DISPLAY C
           MOVE "wxyz" TO C
           GOBACK.
       END PROGRAM EXTTHRB.
