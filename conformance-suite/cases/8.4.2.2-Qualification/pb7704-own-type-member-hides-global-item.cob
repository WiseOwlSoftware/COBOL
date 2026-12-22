*>--- conformance-case
*> id: pb7704-own-type-member-hides-global-item
*> rules: [SR-8.4.2.2.1-4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7704. Rule 4 of qualification (§2002:8.4.1.1, §2014:8.4.1.1, §2023:8.4.2.2.1): a member of a type declaration is no
      *> other definition of a name only while the type-name is referenced in no TYPE clause "in the source unit", and a source
      *> unit includes "any contained source units" (the definition in clause 4).
      *> In the contained program X is declared by its own type T, which T2 references, so the name is the contained program's
      *> (§2002:8.4.5.1 3a, §2014:8.4.5.1 3a, §2023:8.4.6.2.1 GR3a) and not the global X of G; and a member of a type declaration, which has
      *> no storage, is referenced only through an item of the type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 X PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7704FI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704FI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 X PIC X.
       01 T2 TYPEDEF.
          05 Y TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X
           GOBACK.
       END PROGRAM PB7704FI.
       END PROGRAM PB7704F.
