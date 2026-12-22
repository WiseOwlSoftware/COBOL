*>--- conformance-case
*> id: pb7704_type_reference_scope
*> rules: [SR-8.4.2.2.1-4, 2014-SR-8.4.1.1-4, 2014-SR-8.4.1.1-p1,
*>    2014-GR-13.18.58.3-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7704. Rule 4 of qualification (§2002:8.4.1.1, §2014:8.4.1.1, §2023:8.4.2.2.1): a member of a type declaration is no
      *> other definition of a name only while the type-name is referenced in no TYPE clause "in the source unit", and a source
      *> unit includes "any contained source units" (the definition in clause 4).
      *> (1) The contained program declares a T1 of its own, so its TYPE clause names that one and the containing program's T1 is
      *>     referenced nowhere: X is the item of G there, and the copy in R below.
      *> (2) T3 is referenced in the containing program, and the second contained program declares an X itself, which is the item its X
      *>     names whatever a global type declares (§2002:8.4.5.1 3a, §2023:8.4.6.2.1 GR3a).
      *> (3) Z OF H is unique through its qualifier although T3 has a Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF GLOBAL.
          05 X PIC X.
       01 G.
          05 X PIC X VALUE "G".
       01 T3 TYPEDEF GLOBAL.
          05 Z PIC X.
       01 H.
          05 Z PIC X VALUE "H".
       01 R3 TYPE T3 GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X
           DISPLAY Z OF H
           MOVE "3" TO Z OF R3
           CALL "PB7704CI"
           CALL "PB7704CJ"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 X PIC X.
       01 R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "I" TO R
           DISPLAY X
           GOBACK.
       END PROGRAM PB7704CI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704CJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC X VALUE "O".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY Z
           DISPLAY Z OF R3
           GOBACK.
       END PROGRAM PB7704CJ.
       END PROGRAM PB7704C.
