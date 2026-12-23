*>--- conformance-case
*> id: external-type-based-subject
*> rules: [SR-13.16.3-5, GR-13.18.22.4-3, GR-13.18.57.4-1]
*> source-format: free
*> portable: unverified
*>---
      *> 13.16.3 SR5: "The EXTERNAL clause shall not be specified in the same data description entry as the REDEFINES
      *> or BASED clause."
      *> 13.18.57.4 GR1: "The effect of the TYPE clause is as though the data description identified by type-name-1
      *> had been coded in place of the TYPE clause"; the clauses it excludes do not include EXTERNAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTBAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B TYPEDEF EXTERNAL PIC X.
       01 C TYPE B BASED.
       PROCEDURE DIVISION.
           STOP RUN.
