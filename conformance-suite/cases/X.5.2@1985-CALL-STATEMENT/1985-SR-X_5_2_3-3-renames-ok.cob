      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-3-renames-ok
      *> rules: [1985-SR-X.5.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_5_2_3-3-renames:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALREN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  WA PIC X(2) VALUE "AB".
           05  WB PIC X(2) VALUE "CD".
       66  W66G RENAMES WA THRU WB.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CALRENS-C" USING WA.
           STOP RUN.
       END PROGRAM CALREN-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALRENS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(2).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALRENS-C.
