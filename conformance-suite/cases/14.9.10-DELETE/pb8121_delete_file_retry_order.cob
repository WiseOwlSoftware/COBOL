      *>--- conformance-case
      *> id: pb8121_delete_file_retry_order
      *> rules: [GR-14.9.10.4-12]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8121. ISO 14.9.10.4 GR12: several file-name-1 give
      *> the results of a separate DELETE FILE statement for each, in
      *> the order specified, so the function of the retry-phrase is
      *> activated for each file, and for F-B it reads the I-O status
      *> 00 that the deletion of F-A stored.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8121DLF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ST PIC XX.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-ST RETURNING L-N.
           DISPLAY "RETRY READS " L-ST
           MOVE 1 TO L-N
           GOBACK.
       END FUNCTION PB8121DLF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8121DL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8121DLF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "pb8121dla.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb8121dlb.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 A-ST PIC XX VALUE "AA".
       01 B-ST PIC XX VALUE "BB".
       PROCEDURE DIVISION.
           OPEN OUTPUT F-A F-B
           CLOSE F-A F-B
           MOVE "AA" TO A-ST
           MOVE "BB" TO B-ST
           DELETE FILE F-A F-B RETRY PB8121DLF(A-ST) TIMES
           DISPLAY "STATUS " A-ST " " B-ST
           STOP RUN.
       END PROGRAM PB8121DL.
