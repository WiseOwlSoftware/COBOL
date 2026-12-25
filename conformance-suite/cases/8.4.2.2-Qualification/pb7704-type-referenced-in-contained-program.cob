*>--- conformance-case
*> id: pb7704-type-referenced-in-contained-program
*> rules: [SR-8.4.2.2.1-4, 2014-SR-8.4.1.1-4, 2014-SR-8.4.1.1-p1,
*>    SR-8.4.2.2.1-p1, 2002-SR-8.4.1.1-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb7704-type-referenced-in-contained-program-control
*> source-format: free
*>---
      *> kb/Work PB7704. Rule 4 of qualification (§2002:8.4.1.1, §2014:8.4.1.1, §2023:8.4.2.2.1): a member of a type declaration is no
      *> other definition of a name only while the type-name is referenced in no TYPE clause "in the source unit", and a source
      *> unit includes "any contained source units" (the definition in clause 4).
      *> The only TYPE clause that names T1 is the contained program's, so the containing program's unqualified X, in G and in T1,
      *> is not unique.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF GLOBAL.
          05 X PIC X.
       01 G.
          05 X PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X *> <<
           CALL "PB7704AI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704AI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GOBACK.
       END PROGRAM PB7704AI.
       END PROGRAM PB7704A.
