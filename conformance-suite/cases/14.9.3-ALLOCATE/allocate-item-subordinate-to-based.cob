      *>--- conformance-case
      *> id: allocate-item-subordinate-to-based
      *> rules: [SR-14.9.3.3-1, 2014-SR-14.9.3.2-1, 2002-SR-14.8.3.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: allocate-item-subordinate-to-based-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.3 SR1: "The data item referenced by data-name-1
      *> shall be described with the BASED clause." The BASED clause is
      *> in the entry of R; the entry of F has none. Fails if F is
      *> accepted because it lies in the storage of a based item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R BASED.
          05 E PIC X(3).
          05 F PIC X(5).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ALLOCATE F RETURNING P.
           STOP RUN.
