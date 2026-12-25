      *>--- conformance-case
      *> id: c13n2-linkage-returning-conformance-ok
      *> rules: [SR-13.7.3-3, 2014-SR-13.7.2-3, 2002-SR-13.6.2-3, 2002-SR-13.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-linkage-returning-conformance: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2LMK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RG PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C13N2LSK" AS NESTED RETURNING RG
           DISPLAY RG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2LSK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 SG PIC X(3).
       PROCEDURE DIVISION RETURNING SG.
       S1.
           MOVE "ABC" TO SG
           GOBACK.
       END PROGRAM C13N2LSK.
       END PROGRAM C13N2LMK.
