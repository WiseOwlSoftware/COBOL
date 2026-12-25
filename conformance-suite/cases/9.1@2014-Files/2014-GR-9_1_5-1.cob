      *>--- conformance-case
      *> id: 2014-GR-9_1_5-1
      *> rules: [2014-GR-9.1.5-1, 2014-GR-9.1.3-p3, 2002-GR-9.1.5-1,
      *>    GR-9.1.5-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.1.5 GR1 (§2002:9.1.5 and §2023:9.1.5 the same): "An
      *> external file connector may be referenced from any runtime
      *> element that describes that file connector." The program
      *> P915FN opens XF for output and writes a record; the function
      *> FNW915, which describes the same external file connector and
      *> has no OPEN statement, writes the second record. P915FN reads
      *> both.
      *> Fails if the function has a file connector of its own: its
      *> WRITE is then unsuccessful, for that connector is not open,
      *> and the second record is not in the file.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNW915.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g915fn.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-REC PIC X(4).
       LINKAGE SECTION.
       01 L-R PIC 9.
       PROCEDURE DIVISION RETURNING L-R.
       F-P.
           MOVE "FUNC" TO XF-REC.
           WRITE XF-REC.
           MOVE 1 TO L-R.
           GOBACK.
       END FUNCTION FNW915.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P915FN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNW915.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g915fn.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT XF.
           MOVE "MAIN" TO XF-REC.
           WRITE XF-REC.
           COMPUTE N = FUNCTION FNW915.
           CLOSE XF.
           OPEN INPUT XF.
           READ XF AT END MOVE "NONE" TO XF-REC END-READ
           DISPLAY XF-REC
           READ XF AT END MOVE "NONE" TO XF-REC END-READ
           DISPLAY XF-REC
           CLOSE XF.
           STOP RUN.
       END PROGRAM P915FN.
