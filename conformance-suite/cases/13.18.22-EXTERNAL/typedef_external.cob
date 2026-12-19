*>--- conformance-case
*> id: typedef_external
*> rules: [GR-13.18.22.4-3]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> EXTERNAL type declaration (ISO 13.18.22 SR1/GR2/GR3 + 13.18.58.3 SR3, COBOL-2023; 2002 and 2014 forbid it, §2002:13.14.2 SR5,
      *> kb/Work PB5710; P10 Step 16 -
      *> the former COBOL1534 stage LIFTED). EXTERNAL on a level-1 TYPEDEF puts the external attribute on
      *> the RECORDS declared with that type (13.18.22 GR3 - the type declaration itself has no storage,
      *> 13.18.58.4 GR2): each level-1 TYPE reference becomes an EXTERNAL record sharing ONE run-unit
      *> ExternalStore cell by its externalized name (GR1/GR5/GR6). MAIN sets the fields, the called program
      *> (its own identical declarations, same run unit) reads them and writes back - both directions prove
      *> the ONE shared storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDEF-EXT-P10TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CFG-T TYPEDEF IS EXTERNAL.
          05 CFG-NAME PIC X(5).
          05 CFG-NUM  PIC 9(3).
       01 SHARED-CFG TYPE CFG-T.
01  CFG-NUM-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO CFG-NAME OF SHARED-CFG.
           MOVE 123 TO CFG-NUM OF SHARED-CFG.
           CALL "TYPEDEF-EXT-SUB-P10TS".
           MOVE CFG-NUM OF SHARED-CFG TO CFG-NUM-E1
           DISPLAY "MAIN=[" CFG-NAME OF SHARED-CFG "]["
               CFG-NUM-E1 "]".
           STOP RUN.
       END PROGRAM TYPEDEF-EXT-P10TS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDEF-EXT-SUB-P10TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CFG-T TYPEDEF IS EXTERNAL.
          05 CFG-NAME PIC X(5).
          05 CFG-NUM  PIC 9(3).
       01 SHARED-CFG TYPE CFG-T.
01  CFG-NUM-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE CFG-NUM OF SHARED-CFG TO CFG-NUM-E1
           DISPLAY "SUB=[" CFG-NAME OF SHARED-CFG "]["
               CFG-NUM-E1 "]".
           MOVE 456 TO CFG-NUM OF SHARED-CFG.
           EXIT PROGRAM.
