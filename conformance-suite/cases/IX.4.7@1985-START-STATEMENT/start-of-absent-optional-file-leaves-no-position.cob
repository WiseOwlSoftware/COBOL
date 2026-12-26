      *>--- conformance-case
      *> id: start-of-absent-optional-file-leaves-no-position
      *> rules: [1985-GR-IX.4.7.4-8, 2002-GR-14.8.37.3-7,
      *>    2014-GR-14.9.37.3-7, GR-14.9.41.4-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.4 GR7 (§2014:14.9.37.3 GR7, §2002:14.8.37.3 GR7,
      *> §1985:IX.4.7.4 GR8 alike): "Following the unsuccessful
      *> execution of a START statement, the file position indicator is
      *> set to indicate that no valid record position has been
      *> established."
      *> The optional input file is not present, so OPEN gives 05 and
      *> sets the indicator to say so. START is then unsuccessful with
      *> the invalid key condition (§2023:14.9.41.4 GR5), status 23.
      *> The indicator no longer says that the file is absent, so the
      *> READ NEXT is not the at end condition (10): it is status 46,
      *> which the AT END phrase does not take. The USE procedure shows
      *> it and ends the run unit, which leaves the implementor nothing
      *> to decide after the critical status.
      *> Fails if START leaves the indicator of the absent file: the
      *> READ then runs its AT END phrase with 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S1STA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL XF ASSIGN TO "P7S1STA.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  X-REC.
           05  X-KEY  PIC X(4).
           05  X-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       X-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON XF.
       X-ERR-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN INPUT XF.
           DISPLAY "OPEN " FS.
           MOVE "K001" TO X-KEY.
           START XF KEY IS EQUAL TO X-KEY
               INVALID KEY DISPLAY "START INVALID " FS
               NOT INVALID KEY DISPLAY "START NOT INVALID " FS
           END-START.
           READ XF NEXT RECORD
               AT END DISPLAY "READ AT END " FS
               NOT AT END DISPLAY "READ NOT AT END " FS
           END-READ.
           DISPLAY "AFTER THE READ".
           STOP RUN.
