*>--- conformance-case
*> id: a42-special-names-cursor
*> rules: [SR-12.3.7.3-1, SR-12.3.7.3-4, SR-12.3.7.3-29, SR-12.3.7.3-30, GR-12.3.7.4-15, GR-12.3.7.4-16,
*>    DOC-A.1-45, DOC-A.4.2-25, GR-9.2.4-p1, GR-9.2.4-p4, GR-9.2.5-p1, GR-9.2.5-p3, 2014-SR-12.3.6.2-1,
*>    2014-SR-12.3.6.2-4, 2014-SR-12.3.6.2-29, 2014-SR-12.3.6.2-30, 2014-DOC-A.4.1-24, 2014-DOC-A.1-42,
*>    2014-FMT-12.3.6.1, 2014-GR-12.3.6.3-15, 2014-GR-14.9.1.3-18, 2014-GR-14.9.1.3-23, 2014-GR-9.2.4-p1,
*>    2014-GR-9.2.4-p4, 2014-GR-9.2.5-p1, 2014-GR-9.2.5-p2, 2014-GR-9.2.5-p3, 2002-GR-12.2.6.3-15,
*>    2002-GR-14.8.1.3-23]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 12.3.7 - the SPECIAL-NAMES CURSOR clause (item 25)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42CURS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CUR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CUR PIC 9(6).
       01 WS-X PIC X.
       PROCEDURE DIVISION.
           STOP RUN.
