      *>--- conformance-case
      *> id: pb7916-baseconvert-index-function
      *> rules: [AR-15.12.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7916. "Argument-1 shall be a usage display or
      *> national data item or literal" (§2023:15.12.3 AR1). MAX of
      *> index data items is an index function, whose data item is an
      *> index data item (§2023:8.5.2.8 GR2), so its usage is index.
      *> Refused at 2023, where BASECONVERT begins.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB7916BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 X PIC X(20).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BASECONVERT
             (FUNCTION MAX (IX1 IX2) 16 10) TO X
           STOP RUN.
