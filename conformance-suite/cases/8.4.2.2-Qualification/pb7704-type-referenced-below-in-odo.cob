*>--- conformance-case
*> id: pb7704-type-referenced-below-in-odo
*> rules: [SR-8.4.2.2.1-4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7704. Rule 4 of qualification (§2002:8.4.1.1, §2014:8.4.1.1, §2023:8.4.2.2.1): a member of a type declaration is no
      *> other definition of a name only while the type-name is referenced in no TYPE clause "in the source unit", and a source
      *> unit includes "any contained source units" (the definition in clause 4).
      *> The reference is the DEPENDING ON phrase of the containing program's data division, which precedes the contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF GLOBAL.
          05 N PIC 9.
       01 G.
          05 N PIC 9 VALUE 2.
       01 TB.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "A" TO TB
           CALL "PB7704BI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704BI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GOBACK.
       END PROGRAM PB7704BI.
       END PROGRAM PB7704B.
