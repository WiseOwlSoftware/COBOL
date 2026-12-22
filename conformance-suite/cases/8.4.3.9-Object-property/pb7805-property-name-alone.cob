      *>--- conformance-case
      *> id: pb7805-property-name-alone
      *> rules: [FMT-8.4.3.9.2, 2002-FMT-8.4.2.9.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO general format of the object property (2002 and 2014
      *> 8.4.2.9.1, 2023 8.4.3.9.2): "property-name-1 OF" and the
      *> object or the class. BAL alone is a word the REPOSITORY
      *> paragraph declares as a property-name, and names no data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7805K
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY BAL.
           STOP RUN.
       END PROGRAM PB7805N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB7805K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BAL PIC 9(4) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB7805K.
