*>--- conformance-case
*> id: a42-screen-section
*> rules: [GR-9.2.3-1, GR-9.2.3-2, GR-9.2.3-3, GR-9.2.3-4, SR-13.9.3-1,
*>    GR-13.9.4-1, SR-13.17.3-1, SR-13.17.3-2, SR-13.17.3-3,
*>    SR-13.17.3-4, SR-13.17.3-5, SR-13.17.3-6, SR-13.17.3-7,
*>    SR-13.17.3-8, SR-13.17.3-9, SR-13.17.3-10, GR-13.17.4-1,
*>    GR-13.17.4-2, SR-13.18.33.3-6, GR-14.6.2.3.2-L2.4, FMT-13.9.2,
*>    FMT-13.17.2, DOC-A.1-199, GR-9.2.1-p1, GR-8.3.2.2.27-p1,
*>    DOC-A.4.2-8, DOC-A.4.2-11, DOC-A.4.2-20, DOC-A.4.2-22,
*>    GR-9.2.1-p2, GR-9.2.6-p1, GR-13.9.1-p1, GR-13.17.1-p1,
*>    2014-GR-A.4-p1, 2014-DOC-A.4.1-8, 2014-DOC-A.4.1-11,
*>    2014-DOC-A.4.1-20, 2014-DOC-A.4.1-22, 2014-DOC-A.1-181,
*>    2014-FMT-13.2.1, 2014-FMT-8.4.1.1.1, 2014-SR-13.17.2-1,
*>    2014-SR-13.17.2-2, 2014-SR-13.17.2-3, 2014-SR-13.17.2-4,
*>    2014-SR-13.17.2-5, 2014-SR-13.17.2-6, 2014-SR-13.17.2-7,
*>    2014-SR-13.17.2-8, 2014-SR-13.17.2-9, 2014-SR-13.17.2-10,
*>    2014-GR-13.17.3-1, 2014-GR-13.17.3-2, 2014-SR-13.9.2-1,
*>    2014-SR-13.18.33.2-6, 2014-GR-14.6.2.1.2.1-L2.3,
*>    2014-GR-8.3.1.1.1.26-p1, 2014-GR-9.2.1-p1, 2014-GR-9.2.1-p2,
*>    2014-GR-9.2.1-p3, 2014-GR-9.2.6-p1, 2014-GR-13.9-p1,
*>    2014-GR-13.17-p1, 2014-FMT-13.18.20.1, 2014-FMT-13.9.1,
*>    2014-FMT-13.17.1]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.9 - the SCREEN SECTION header (A.4.2 items 8 and 22)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42SEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
       PROCEDURE DIVISION.
           STOP RUN.
