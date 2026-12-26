      *>--- conformance-case
      *> id: file_section_item_persists
      *> rules: [GR-8.6.4-p6, 2014-GR-8.6.3-p6, 2002-GR-8.6.3-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.4 (§2014:8.6.3, §2002:8.6.3): data items and file
      *> connectors defined in the working-storage or file section of
      *> a "source element that is not an initial program are static
      *> items", and they persist.
      *> The first CALL reads the record and leaves the file open. The
      *> second does no input-output and displays the record item,
      *> which still holds the record. The third closes the file.
      *> Fails if the record area is allocated or cleared each time the
      *> program is activated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSPERM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fspers.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  WHAT PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCD" TO FR
           WRITE FR
           CLOSE F
           MOVE "READ" TO WHAT
           CALL "FSPERS" USING WHAT
           MOVE "SHOW" TO WHAT
           CALL "FSPERS" USING WHAT
           MOVE "CLOSE" TO WHAT
           CALL "FSPERS" USING WHAT
           STOP RUN.
       END PROGRAM FSPERM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSPERS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "fspers.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  GR PIC X(4).
       LINKAGE SECTION.
       01  WHAT PIC X(5).
       PROCEDURE DIVISION USING WHAT.
       SUB-P.
           EVALUATE WHAT
               WHEN "READ"
                   OPEN INPUT G
                   READ G AT END DISPLAY "NO RECORD" END-READ
                   DISPLAY "READ"
               WHEN "SHOW"
                   DISPLAY "RECORD [" GR "]"
               WHEN OTHER
                   CLOSE G
                   DISPLAY "CLOSED"
           END-EVALUATE
           GOBACK.
       END PROGRAM FSPERS.
