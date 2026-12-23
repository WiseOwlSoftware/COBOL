*>--- conformance-case
*> id: constant-record-weak-external-type
*> rules: [SR-13.16.3-13, GR-13.18.22.4-3]
*> source-format: free
*> portable: unverified
*>---
      *> 13.16.3 SR13: "If the CONSTANT RECORD clause is specified with the EXTERNAL clause, there shall also be a TYPE
      *> clause that specifies a strongly typed definition." B is external and not STRONG.
      *> 13.18.57.4 GR1: "The effect of the TYPE clause is as though the data description identified by type-name-1
      *> had been coded in place of the TYPE clause"; the clauses it excludes do not include EXTERNAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B TYPEDEF EXTERNAL.
          05 X PIC X VALUE "v".
       01 C TYPE B CONSTANT RECORD.
       PROCEDURE DIVISION.
           STOP RUN.
