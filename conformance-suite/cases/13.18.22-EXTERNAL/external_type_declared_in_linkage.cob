      *>--- conformance-case
      *> id: external_type_declared_in_linkage
      *> rules: [SR-13.18.22.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR1: "The EXTERNAL clause may be specified
      *> only in file description entries, in level 1 data description
      *> entries in the working-storage section, and in level 1 type
      *> declarations." The words on the working-storage section belong
      *> to the data description entries. The linkage section has type
      *> declaration entries too (§2023:13.7.2), and T stands there.
      *> The record R of T is external (§2023:13.18.22.4 GR3), so the
      *> called program shows ABCD and the calling one then WXYZ. Fails
      *> if EXTERNAL in a type declaration is refused outside the
      *> working-storage section, or has no effect there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTYLK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R TYPE T.
       LINKAGE SECTION.
       01  T TYPEDEF EXTERNAL.
           05  V PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO V OF R
           CALL "EXTTYLKS"
           DISPLAY V OF R
           STOP RUN.
       END PROGRAM EXTTYLK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTYLKS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R TYPE T.
       LINKAGE SECTION.
       01  T TYPEDEF EXTERNAL.
           05  V PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY V OF R
           MOVE "WXYZ" TO V OF R
           GOBACK.
       END PROGRAM EXTTYLKS.
