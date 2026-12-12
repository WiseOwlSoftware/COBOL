      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4652-object-view-super-subject-position
      *> rules: [SR-8.4.3.5.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.4.3.5.3 SR1 - Identifier-1 shall be of class object; the predefined object references
      *> SUPER and NULL shall not be specified. The refusal is about the word SUPER and is reported
      *> there (kb/Work PB4652), not at the statement.
      *> The word sits at (line 18, column 15) of the statement below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4652D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           IF SUPER AS UNIVERSAL = O DISPLAY 'Y' END-IF.
           STOP RUN.
      *>--- test
      *> id: pb1551-invoke-by-reference-view
      *> rules: [SR-8.4.3.5.3-2, SR-14.9.23.3-20]
      *> portable: unverified
      *>---
      *> kb/Work PB1551 review R1-1 - ISO 14.9.23.3 SR20: "If
      *> identifier-3 does not reference an address-identifier,
      *> identifier-3 is a receiving operand" (cite.py: OK 14.9.23.3
      *> 20)), and ISO 8.4.3.5.3 SR2: "An object-view shall not be
      *> specified as a receiving operand." (cite.py: OK 8.4.3.5.3 2)) -
      *> COBOL2871. It was a parse error re-coded to 8.9 on the word
      *> AS (COBOL0901).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551IVM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB1551IVM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551IVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 X PIC X(4).
       PROCEDURE DIVISION.
           INVOKE O "M" USING BY REFERENCE O AS UNIVERSAL.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1551IVC.
