*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: a42-accept-screen-exception
*> rules: [FMT-14.9.1.2, GR-14.9.1.4-24, GR-14.5.3.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.1.2 Format 3 (screen) - the UNPOSITIONED shape with the exception phrases (item 1). The printed
      *> format brackets the AT phrase and the [| ON EXCEPTION | NOT ON EXCEPTION |] group independently, so
      *> ACCEPT screen-name-1 ON EXCEPTION ... is Format 3 with no AT, LINE or COLUMN phrase.
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed, so the statement
      *> draws the named COBOL1707. Why it can fail: the exception phrases were bound to the positioning
      *> phrase, so this shape drew "unexpected 'ON'" (COBOL0307, then COBOL2269) and COBOL0901 for END-ACCEPT.
      *> ISO 14.5.3.3: no enclosing statement may take the phrases here, so they are this ACCEPT's.
      *> Witness for kb/Work PB1528.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42ACC3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X TO WS-X.
       PROCEDURE DIVISION.
           ACCEPT SG
               ON EXCEPTION DISPLAY "E"
               NOT ON EXCEPTION DISPLAY "N"
           END-ACCEPT.
           STOP RUN.
*>--- test
*> id: a42-accept-screen-positioned
*> rules: [SR-14.9.1.3-4, SR-14.9.1.3-5, GR-14.9.1.4-13, GR-14.9.1.4-14, GR-14.9.1.4-15, GR-14.9.1.4-16, GR-14.9.1.4-17, GR-14.9.1.4-18, GR-14.9.1.4-19, GR-14.9.1.4-20, GR-14.9.1.4-21, GR-14.9.1.4-22, GR-14.9.1.4-23, GR-14.9.1.4-24, GR-14.9.1.4-25, FMT-14.9.1.2]
*> portable: unverified
*>---
      *> ISO 14.9.1 - ACCEPT format 3 with the AT LINE/COLUMN positioning phrase and ON EXCEPTION (item 1)
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42ACC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X TO WS-X.
       PROCEDURE DIVISION.
           ACCEPT SG AT LINE NUMBER 5 COLUMN NUMBER 10
               ON EXCEPTION CONTINUE
           END-ACCEPT.
           STOP RUN.
*>--- test
*> id: a42-accept-screen-minimal
*> rules: [SR-14.9.1.3-4, SR-14.9.1.3-5, GR-14.9.1.4-13, GR-14.9.1.4-14, GR-14.9.1.4-15, GR-14.9.1.4-16, GR-14.9.1.4-17, GR-14.9.1.4-18, GR-14.9.1.4-19, GR-14.9.1.4-20, GR-14.9.1.4-21, GR-14.9.1.4-22, GR-14.9.1.4-23, GR-14.9.1.4-25, FMT-14.9.1.2, DOC-A.1-3, DOC-A.1-4]
*> portable: unverified
*>---
      *> ISO 14.9.1 - ACCEPT format 3 (screen), item 1 - the MINIMAL shape, token-identical to the format-1 device ACCEPT
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42ACC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X TO WS-X.
       PROCEDURE DIVISION.
           ACCEPT SG END-ACCEPT.
           STOP RUN.
