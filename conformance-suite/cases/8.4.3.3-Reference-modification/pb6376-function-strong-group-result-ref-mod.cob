*>--- conformance-case
*> id: pb6376-function-strong-group-result-ref-mod
*> rules: [SR-8.4.3.3.3-2, GR-8.4.3.2.4-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6376. ISO 8.4.3.3.3 SR2: "If identifier-1 is a function-identifier, it shall reference an
      *> alphanumeric, boolean, or national function." The temporary of FUNCTION STRF takes the class and category of
      *> its RETURNING item (8.4.3.2.4 GR1), a strongly-typed group, whose class is its type-name (8.5.2.1), none of
      *> SR2's three, so its result is not reference-modified (COBOL1629). The same reference to an alphanumeric
      *> group result is legal (pb6376_function_group_result_ref_mod).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. STRF6376.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 S1 PIC X(3).
          05 S2 PIC X(3).
       LINKAGE SECTION.
       01 R TYPE ST.
       PROCEDURE DIVISION RETURNING R.
           MOVE "ABC" TO S1 OF R
           GOBACK.
       END FUNCTION STRF6376.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6376S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION STRF6376.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION STRF6376 () (2:2) TO X
           STOP RUN.
       END PROGRAM PB6376S.
