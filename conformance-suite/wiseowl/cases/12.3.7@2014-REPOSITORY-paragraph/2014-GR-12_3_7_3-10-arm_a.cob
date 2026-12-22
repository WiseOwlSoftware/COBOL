      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-10-arm_a
      *> rules: [2014-GR-12.3.7.3-10]
      *> accept: [2014]
      *> files: [s021pa_lib.cbl]
      *> build: ["s021pa_lib.cbl > S021P", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021ENTRY.
       PROCEDURE DIVISION.
           CALL "S021M"
           STOP RUN.
       END PROGRAM S021ENTRY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
           DISPLAY "GROUP " N
           GOBACK.
       END PROGRAM S021P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S021P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
           CALL S021P USING W
           STOP RUN.
       END PROGRAM S021M.
