      *>--- conformance-case
      *> id: pb7991-table-value-to-precedes-from-above-expected
      *> rules: [SR-13.18.63.3-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR21 (§2014:13.18.63.2 SR18): "The
      *> specification of subscript-2 in one TO phrase shall be such
      *> that the table element associated with subscript-2 is the
      *> same occurrence or a successive occurrence of the table
      *> element associated with the corresponding subscript-1."
      *> Occurrence 5 precedes occurrence 6, both above the expected
      *> capacity, 4: COBOL1587.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7991C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 4
              INITIALIZED VALUE "a" FROM (6) TO (5).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY T(1)
           STOP RUN.
       END PROGRAM P7991C.
