      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-4-ok
      *> rules: [1985-SR-X.5.2.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_5_2_3-4:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALFN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CALFNS-C" USING BY CONTENT W.
           STOP RUN.
       END PROGRAM CALFN-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALFNS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(3).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALFNS-C.
