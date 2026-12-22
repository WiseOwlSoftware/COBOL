      *>--- conformance-case
      *> id: pb7891-same-as-any-length-in-working-storage
      *> rules: [SR-13.18.2.3-2, 2002-SR-13.16.2.2-1,
      *>    GR-13.18.49.4-1, 2002-GR-13.16.47.3-1,
      *>    2014-GR-13.18.49.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> J is as though described PIC X ANY LENGTH (§2023:13.18.49.4
      *> GR1), in the working-storage section. §2023:13.18.2.3 SR2:
      *> "The ANY LENGTH clause may be specified only in an elementary
      *> level 1 entry in the linkage section".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J SAME AS A.
       LINKAGE SECTION.
       01 A PIC X ANY LENGTH.
       PROCEDURE DIVISION USING A.
       SUB-PARA.
           GOBACK.
       END PROGRAM SUB1.
       END PROGRAM PB7891A.
