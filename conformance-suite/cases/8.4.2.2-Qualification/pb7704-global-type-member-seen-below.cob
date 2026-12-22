*>--- conformance-case
*> id: pb7704-global-type-member-seen-below
*> rules: [SR-8.4.2.2.1-4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7704. Rule 4 of qualification (§2002:8.4.1.1, §2014:8.4.1.1, §2023:8.4.2.2.1): a member of a type declaration is no
      *> other definition of a name only while the type-name is referenced in no TYPE clause "in the source unit", and a source
      *> unit includes "any contained source units" (the definition in clause 4).
      *> The data-names subordinate to a global name are global names (§2002:8.4.5.1.1, §2014:8.4.5.1.1, §2023:8.4.6.2.2), so in the
      *> contained program X names the item of G and the member of T1, both of the containing program: not unique.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF GLOBAL.
          05 X PIC X.
       01 G GLOBAL.
          05 X PIC X VALUE "G".
       01 R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7704EI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7704EI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X
           GOBACK.
       END PROGRAM PB7704EI.
       END PROGRAM PB7704E.
