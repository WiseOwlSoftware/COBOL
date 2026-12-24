      *>--- conformance-case
      *> id: close_for_removal
      *> rules: [DOC-A.3-29]
      *> accept: {from: 2023}
      *> requires: [A.3-28, A.3-29, A.3-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:A.3 item 29: the FOR REMOVAL phrase of CLOSE is
      *> dependent upon the device. An implementation that provides it
      *> takes both forms of the phrase. On a file that is no reel or
      *> unit the close is successful, with a status of class 0
      *> (§2023:9.1.13.2), and the file has its record.
      *> Fails if FOR REMOVAL is refused with REEL or with UNIT, or if
      *> the statement does not end successfully.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSREM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "CLSREM.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "ONE " TO F-REC.
           WRITE F-REC.
           MOVE "??" TO FS.
           CLOSE F UNIT FOR REMOVAL.
           DISPLAY "UNIT CLASS " FS (1:1).
           CLOSE F.
           OPEN EXTEND F.
           MOVE "??" TO FS.
           CLOSE F REEL FOR REMOVAL.
           DISPLAY "REEL CLASS " FS (1:1).
           CLOSE F.
           OPEN INPUT F.
           READ F AT END MOVE "NONE" TO F-REC END-READ.
           DISPLAY F-REC.
           CLOSE F.
           STOP RUN.
