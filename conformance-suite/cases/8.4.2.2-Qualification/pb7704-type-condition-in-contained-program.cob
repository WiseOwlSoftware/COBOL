*>--- conformance-case
*> id: pb7704-type-condition-in-contained-program
*> rules: [SR-8.4.2.2.1-4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7704. Rule 4 of qualification (§2002:8.4.1.1, §2014:8.4.1.1, §2023:8.4.2.2.1): a member of a type declaration is no
      *> other definition of a name only while the type-name is referenced in no TYPE clause "in the source unit", and a source
      *> unit includes "any contained source units" (the definition in clause 4).
      *> The condition-names of T1's members are definitions of the type declaration too, so IS-Y, in G and in T1, is not unique.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF GLOBAL.
          05 A PIC X.
             88 IS-Y VALUE "Y".
       01 G.
          05 H PIC X VALUE "Y".
             88 IS-Y VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF IS-Y DISPLAY "Y" END-IF
           CALL "PB7704DI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704DI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GOBACK.
       END PROGRAM PB7704DI.
       END PROGRAM PB7704D.
