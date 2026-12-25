      *>--- conformance-case
      *> id: external_file_of_two_records
      *> rules: [GR-13.18.22.4-4, 2014-GR-13.18.22.3-2,
      *>    2002-GR-13.16.20.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.4 GR4 (§2014:13.18.22.3 GR2, §2002:13.16.20.3
      *> GR2): with the EXTERNAL clause in a file description entry
      *> "the data contained in all record description entries
      *> subordinate to that file description entry is external and may
      *> be accessed by any runtime element in the run unit that
      *> describes the same file and records as external".
      *> The file has two record descriptions, which share one record
      *> area (the file is open, so the area is accessible). The called
      *> program sees the content that the calling one stored through
      *> R1, by both descriptions, and changes it through R2-B, the
      *> second one.
      *> Fails if only the first record of the file is external: then
      *> R2-B of the called program does not hold DEF, or the calling
      *> program does not see xyz.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTWOR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "exttwor.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  R1 PIC X(6).
       01  R2.
           05  R2-A PIC X(3).
           05  R2-B PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT XF.
           MOVE "ABCDEF" TO R1.
           CALL "EXTTWOS".
           DISPLAY "MAIN " R1 " " R2-B.
           CLOSE XF.
           STOP RUN.
       END PROGRAM EXTTWOR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTWOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "exttwor.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  R1 PIC X(6).
       01  R2.
           05  R2-A PIC X(3).
           05  R2-B PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SUB  " R1 " " R2-B.
           MOVE "xyz" TO R2-B.
           GOBACK.
       END PROGRAM EXTTWOS.
