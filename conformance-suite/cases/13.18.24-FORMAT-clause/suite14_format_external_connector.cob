      *>--- conformance-case
      *> id: suite14_format_external_connector
      *> rules: [GR-13.18.24.4-12, 2014-GR-13.18.24.3-12,
      *>    2002-GR-13.16.22.3-12]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2014:13.18.24.3 GR12: "If the associated file connector is an
      *> external file connector, all file description entries in the
      *> run unit that are associated with that file connector shall
      *> specify the same FORMAT clause."
      *> The legal side: the file description entries of the two
      *> programs are the same, FORMAT CHARACTER DATA with them, so
      *> both are associated with one file connector. The called
      *> program has no OPEN statement. Its WRITE statement is
      *> successful, status 00, because the main program has opened
      *> that connector, and its record is counted with the two of the
      *> main program: 3.
      *> The status item is external, as §2023:14.8.4.2 requires of an
      *> external file.
      *> What a record holds on the medium is the implementor's (GR10),
      *> and exclusions may keep an item from being restored (GR11), so
      *> only the number of the records is shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EXTFM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "s14extfm.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT CHARACTER DATA.
       01  XR PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST PIC X(2) EXTERNAL.
       01  N PIC 9(2) VALUE 0.
       01  N-ED PIC Z9.
       01  AT-END-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT XF
           MOVE "FIRST" TO XR
           WRITE XR
           DISPLAY "MAIN " ST
           CALL "S14EXTFS"
           MOVE "THIRD" TO XR
           WRITE XR
           DISPLAY "MAIN " ST
           CLOSE XF
           OPEN INPUT XF
           PERFORM UNTIL AT-END-SW = "Y"
               READ XF
                   AT END MOVE "Y" TO AT-END-SW
                   NOT AT END ADD 1 TO N
               END-READ
           END-PERFORM
           CLOSE XF
           MOVE N TO N-ED
           DISPLAY "RECORDS " N-ED
           STOP RUN.
       END PROGRAM S14EXTFM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EXTFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "s14extfm.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT CHARACTER DATA.
       01  XR PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST PIC X(2) EXTERNAL.
       PROCEDURE DIVISION.
       SUB-P.
           MOVE "SECND" TO XR
           MOVE "**" TO ST
           WRITE XR
           DISPLAY "SUB " ST
           GOBACK.
       END PROGRAM S14EXTFS.
