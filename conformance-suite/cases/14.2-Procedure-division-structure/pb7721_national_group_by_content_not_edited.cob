*>--- conformance-case
*> id: pb7721_national_group_by_content_not_edited
*> rules: [GR-14.9.25.4-6, GR-14.2.3-9, 2014-GR-14.9.24.3-6]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7721S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NE PIC NN/NNN.
       PROCEDURE DIVISION USING NE.
       END PROGRAM PB7721S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7721M.
      *> 14.2.3 GR9: a BY CONTENT argument of a program with a program-specifier goes into a
      *> record of the formal's description, and "otherwise, a MOVE statement" fills it.  That
      *> MOVE has the rule of 14.9.25.4 GR6: "When a national group item is referenced in a
      *> MOVE statement, no editing or de-editing takes place."  A call of the
      *> program-prototype-name performs the MOVE in this program; a call of a data-name
      *> holds no signature, so the activated program performs it.  Both give "1234  " for
      *> the group and "12/34 " for the elementary item of the same content.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7721S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NG1 PIC N(2) VALUE N"12".
          05 NG2 PIC N(2) VALUE N"34".
       01 NX PIC N(4) VALUE N"1234".
       01 TGT PIC X(7) VALUE "PB7721S".
       PROCEDURE DIVISION.
       MAIN.
           CALL PB7721S USING BY CONTENT NG.
           CALL PB7721S USING BY CONTENT NX.
           CALL TGT USING BY CONTENT NG.
           CALL TGT USING BY CONTENT NX.
           STOP RUN.
       END PROGRAM PB7721M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7721S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NE PIC NN/NNN.
       PROCEDURE DIVISION USING NE.
       MAIN.
           DISPLAY "[" NE "]".
           EXIT PROGRAM.
       END PROGRAM PB7721S.
