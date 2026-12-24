*>--- conformance-case
*> id: a42-set-attribute
*> rules: [SR-14.9.39.3-15, SR-14.9.39.3-16, GR-14.9.39.4-11, DOC-A.4.2-24, SR-8.10-T1.5, SR-8.10-T2.9,
*>    SR-8.10-T3.10, SR-8.10-T3.29, 2014-SR-14.9.35.2-15, 2014-SR-14.9.35.2-16, 2014-DOC-A.4.1-23,
*>    2014-FMT-14.9.35.1, 2014-GR-14.9.35.3-11, 2014-SR-8.10-T1.2, 2014-SR-8.10-T1.28, 2002-GR-14.8.35.3-10]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 14.9.39 - SET format 6 (attribute), item 24 - note the printed format has NO 'TO'
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42SETA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X FROM WS-X.
       PROCEDURE DIVISION.
           SET SG ATTRIBUTE HIGHLIGHT ON.
           STOP RUN.
