*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: a42-ec-screen-perform-when
*> rules: [GR-13.18.14.4-18, GR-13.18.14.4-19, GR-13.18.35.4-14, GR-14.9.11.4-13, GR-14.9.11.4-19]
*> portable: unverified
*>---
      *> ISO 14.9.28 - the EC-SCREEN family in the WHEN phrase of an exception-checking PERFORM (item 10)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42ECP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       PROCEDURE DIVISION.
           PERFORM
               CONTINUE
               WHEN EC-SCREEN-LINE-NUMBER
                   CONTINUE
           END-PERFORM.
           STOP RUN.
*>--- test
*> id: a42-ec-screen-raise
*> rules: [GR-13.18.14.4-18, GR-13.18.14.4-19, GR-13.18.35.4-14, GR-14.9.11.4-13, GR-14.9.11.4-19]
*> portable: unverified
*>---
      *> ISO 14.9.29 - the EC-SCREEN family in the RAISE statement (item 10)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42ECR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       PROCEDURE DIVISION.
           RAISE EXCEPTION EC-SCREEN-ITEM-TRUNCATED.
           STOP RUN.
*>--- test
*> id: a42-ec-screen-turn
*> rules: [GR-13.18.14.4-18, GR-13.18.14.4-19, GR-13.18.35.4-14, GR-14.9.11.4-13, GR-14.9.11.4-19]
*> portable: unverified
*>---
      *> ISO 7.3.25 - the EC-SCREEN family in the TURN compiler directive (item 10);
      *> 14.6.13.1.1 is the exception-name hierarchy the directive selects from.
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       >>TURN EC-SCREEN-FIELD-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42ECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: a42-ec-screen-use
*> rules: [GR-13.18.14.4-18, GR-13.18.14.4-19, GR-13.18.35.4-14, GR-14.9.11.4-13, GR-14.9.11.4-19]
*> portable: unverified
*>---
      *> ISO 14.9.49 - the EC-SCREEN family in a USE statement declarative (item 10).
      *> This line first read "14.6.4", which is Item identification; cite.py --check caught it.
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42ECU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-STARTING-COLUMN.
       D-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           STOP RUN.
*>--- test
*> id: a42-screen-column
*> rules: [SR-13.18.14.3-11, SR-13.18.14.3-12, SR-13.18.14.3-13, GR-13.18.14.4-13, GR-13.18.14.4-14, GR-13.18.14.4-15, GR-13.18.14.4-16, GR-13.18.14.4-17, GR-13.18.14.4-18, GR-13.18.14.4-19, DOC-A.1-199]
*> portable: unverified
*>---
      *> ISO 13.18.14 - the COLUMN clause format 2 (item 7)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42COL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 COLUMN NUMBER IS 5.
       PROCEDURE DIVISION.
           STOP RUN.
