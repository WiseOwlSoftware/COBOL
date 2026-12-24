*>--- conformance-case
*> id: a42-screen-blink
*> rules: [GR-13.18.9.3-1, GR-13.18.9.3-2, FMT-13.18.9.2, DOC-A.4.2-6, SR-8.10-T1.13, 2014-DOC-A.4.1-6,
*>    2014-GR-13.18.9.2-1, 2014-GR-13.18.9.2-2, 2014-SR-8.10-T1.9, 2014-FMT-13.18.9.1, 2002-GR-13.16.9.2-1]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.9 - the BLINK clause (item 6)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42BLNK2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 BLINK.
       PROCEDURE DIVISION.
           STOP RUN.
