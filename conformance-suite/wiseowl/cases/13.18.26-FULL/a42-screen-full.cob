*>--- conformance-case
*> id: a42-screen-full
*> rules: [GR-13.18.26.3-1, GR-13.18.26.3-2, GR-13.18.26.3-3, GR-13.18.26.3-4, GR-13.18.26.3-5, GR-13.18.26.3-6,
*>    GR-13.18.26.3-7, FMT-13.18.26.2, DOC-A.4.2-15, DOC-A.4.2-20, SR-8.10-T2.5, 2014-GR-13.18.26.2-3,
*>    2014-DOC-A.4.1-15, 2014-DOC-A.4.1-20, 2014-SR-13.17.2-8, 2014-GR-13.18.26.2-1, 2014-GR-13.18.26.2-2,
*>    2014-GR-13.18.26.2-4, 2014-GR-13.18.26.2-5, 2014-GR-13.18.26.2-6, 2014-GR-13.18.26.2-7, 2014-SR-8.10-T1.25,
*>    2014-FMT-13.18.26.1, 2002-GR-13.16.24.2-3, 2002-GR-13.16.24.2-4, 2002-GR-13.16.24.2-5,
*>    2002-GR-13.16.24.2-6]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.26 - the FULL clause (item 15)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42FULL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 FULL.
       PROCEDURE DIVISION.
           STOP RUN.
