      *>--- conformance-case
      *> id: 2002-SR-14_1_2-10
      *> rules: [2002-SR-14.1.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR10: "Formats 1 and 2 may be specified in a
      *> source element if and only if that source element is a
      *> function definition, a function prototype definition, a
      *> method definition, a program definition, or a program
      *> prototype definition." Each kind of source element that has
      *> statements is written here in format 1 (with sections) or
      *> format 2 (without): a program and a contained program in
      *> format 1, a function in format 2, a method in format 1 with
      *> declaratives and a second method in format 2.
       IDENTIFICATION DIVISION.
       CLASS-ID. PDFORMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SECTIONED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-PARA.
           DISPLAY "NOT RAISED".
       END DECLARATIVES.
       FIRST-SECT SECTION.
       FIRST-PARA.
           PERFORM SECOND-SECT
           GOBACK.
       SECOND-SECT SECTION.
       SECOND-PARA.
           DISPLAY "METHOD WITH SECTIONS".
       END METHOD SECTIONED.
       METHOD-ID. UNSECTIONED.
       PROCEDURE DIVISION.
           PERFORM SHOW-PARA
           GOBACK.
       SHOW-PARA.
           DISPLAY "METHOD WITHOUT SECTIONS".
       END METHOD UNSECTIONED.
       END FACTORY.
       END CLASS PDFORMC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PDFORMF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           PERFORM SET-PARA
           GOBACK.
       SET-PARA.
           MOVE "FUNC" TO R.
       END FUNCTION PDFORMF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDFORMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PDFORMC
           FUNCTION PDFORMF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN-PARA.
           PERFORM SHOW-SECT
           INVOKE PDFORMC "SECTIONED"
           INVOKE PDFORMC "UNSECTIONED"
           MOVE FUNCTION PDFORMF TO W
           DISPLAY "FUNCTION " W
           CALL "PDFORMN" AS NESTED
           STOP RUN.
       SHOW-SECT SECTION.
       SHOW-PARA.
           DISPLAY "PROGRAM WITH SECTIONS".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDFORMN.
       PROCEDURE DIVISION.
       ONLY-SECT SECTION.
       ONLY-PARA.
           DISPLAY "CONTAINED PROGRAM".
       END PROGRAM PDFORMN.
       END PROGRAM PDFORMP.
