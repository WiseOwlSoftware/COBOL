*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1136-invoke-identifier-2-boolean
*> rules: [SR-14.9.23.3-8]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR8: "Identifier-2 shall reference an alphanumeric or
      *> national data item."  MB is PIC 1(8), class boolean, so it cannot
      *> hold the method name even through the universal receiver U that
      *> SR7 requires.  kb/Work PB1136 (the national half of SR8 is the
      *> positive golden pb1136_invoke_selector_forms).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 MB PIC 1(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE U MB.
           STOP RUN.
       END PROGRAM PB1136N3.
*>--- test
*> id: pb850-invoke-identifier-2-national-edited
*> rules: [SR-14.9.23.3-8]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR8: "Identifier-2 shall reference an alphanumeric or
      *> national data item." MN is PIC NN0NN, category NATIONAL-EDITED
      *> (§2023:8.5.2.11), a category of its own in §2023:8.5.2.1 Table 2, so it is not
      *> a national data item and cannot hold the method name. The screen read
      *> the category alone and accepted it (kb/Work PB850).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB850INE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 MN PIC NN0NN.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE U MN.
           STOP RUN.
       END PROGRAM PB850INE.
*>--- test
*> id: pb1021-address-identifier-relation-at-85
*> rules: [SR-14.9.23.3-9]
*> portable: unverified
*>---
      *> kb/Work PB1021 - an address-identifier as a relation operand
      *> (ISO 8.8.4.2.2 Format 3; 8.4.3.1.2 identifier Format 9). The
      *> address-identifier arrived in COBOL-2002 with the pointer classes,
      *> so at COBOL-85 the operand draws the introduction gate COBOL0900
      *> (VersionConformancePass.VisitAddressIdentifier) - the SAME gate the
      *> CALL argument draws, because both spell the one addressIdentifier
      *> rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1021N85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 Y PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
           IF ADDRESS OF X = ADDRESS OF Y DISPLAY "EQ".
           STOP RUN.
