*>--- conformance-case
*> id: strong-type-dpc-in-both-control
*> rules: [GR-8.5.3.1-2, 2014-GR-8.5.3-2, 2002-GR-8.5.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of w66g-pb1475-strong-type-dpc-differs: the clause DECIMAL-POINT IS COMMA is in effect for both type
*> declarations, so their period picture symbols match (§2023:8.5.3.1 GR2), and the CALL conforms. The period is an
*> insertion character in both: 234 is edited as 2.34.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W66GES IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T1 TYPEDEF STRONG.
           05  F           PIC 9.99.
       01  L TYPE T1.
       PROCEDURE DIVISION USING L.
       END PROGRAM W66GES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W66GEC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM W66GES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF STRONG.
           05  F           PIC 9.99.
       01  A TYPE T1.
       PROCEDURE DIVISION.
           MOVE 234 TO F OF A.
           CALL W66GES USING A.
           STOP RUN.
       END PROGRAM W66GEC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W66GES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF STRONG.
           05  F           PIC 9.99.
       LINKAGE SECTION.
       01  L TYPE T1.
       PROCEDURE DIVISION USING L.
           DISPLAY F OF L.
           GOBACK.
       END PROGRAM W66GES.
