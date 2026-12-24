*>--- conformance-case
*> id: a42-screen-required
*> rules: [GR-13.18.47.3-1, GR-13.18.47.3-2, GR-13.18.47.3-3, GR-13.18.47.3-4, GR-13.18.47.3-5, GR-13.18.47.3-6,
*>    GR-13.18.47.3-7, FMT-13.18.47.2, DOC-A.4.2-18, SR-8.10-T3.9, 2014-GR-13.18.47.2-3, 2014-DOC-A.4.1-18,
*>    2014-GR-13.18.47.2-1, 2014-GR-13.18.47.2-2, 2014-GR-13.18.47.2-4, 2014-GR-13.18.47.2-5, 2014-GR-13.18.47.2-6,
*>    2014-GR-13.18.47.2-7, 2014-SR-8.10-T1.57, 2014-FMT-13.18.47.1, 2002-GR-13.16.45.2-4,
*>    2002-GR-13.16.45.2-5, 2002-GR-13.16.45.2-6, 2002-GR-13.16.45.2-7]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.47 - the REQUIRED clause (item 18)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42REQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 REQUIRED.
       PROCEDURE DIVISION.
           STOP RUN.
