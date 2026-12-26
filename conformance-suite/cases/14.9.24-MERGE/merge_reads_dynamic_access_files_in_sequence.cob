      *>--- conformance-case
      *> id: merge_reads_dynamic_access_files_in_sequence
      *> rules: [GR-14.9.24.4-7, 2014-GR-14.9.23.3-7,
      *>    2002-GR-14.8.23.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR7 b (§2014:14.9.23.3 GR7 b, §2002:14.8.23.3
      *> GR7 b): "Each record is obtained as if a READ statement with
      *> the NEXT phrase" had been executed. Both files of the USING
      *> phrase are in the dynamic access mode, where NEXT decides that
      *> a READ is sequential. FR is a relative file, and its relative
      *> key names record 2 when MERGE begins; FX is an indexed file.
      *> FR holds the records A, C and E and FX holds B and D, with the
      *> keys 10 to 50, so the five are returned in that order, each
      *> once.
      *> Fails if the records of a file in the dynamic access mode are
      *> read by their key: record 2 of FR alone, or again and again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3MDY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "P7S3MDW.DAT".
           SELECT FR ASSIGN TO "P7S3MDR.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT FX ASSIGN TO "P7S3MDX.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  S-REC.
           05  S-KEY PIC 99.
           05  S-TXT PIC X.
       FD  FR.
       01  R-REC PIC X(3).
       FD  FX.
       01  X-REC.
           05  X-KEY PIC XX.
           05  X-TXT PIC X.
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT FR FX.
           MOVE 1 TO RK.
           MOVE "10A" TO R-REC.
           PERFORM WRITE-R.
           MOVE 2 TO RK.
           MOVE "30C" TO R-REC.
           PERFORM WRITE-R.
           MOVE 3 TO RK.
           MOVE "50E" TO R-REC.
           PERFORM WRITE-R.
           MOVE "20B" TO X-REC.
           PERFORM WRITE-X.
           MOVE "40D" TO X-REC.
           PERFORM WRITE-X.
           CLOSE FR FX.
           MOVE 2 TO RK.
           MERGE SW ON ASCENDING KEY S-KEY USING FR FX
               OUTPUT PROCEDURE IS OUT-S.
           DISPLAY "DONE".
           STOP RUN.
       WRITE-R.
           WRITE R-REC INVALID KEY DISPLAY "INVALID KEY" END-WRITE.
       WRITE-X.
           WRITE X-REC INVALID KEY DISPLAY "INVALID KEY" END-WRITE.
       OUT-S SECTION.
       OUT-P.
           PERFORM RETURN-P UNTIL AT-END = "Y".
           GO TO OUT-X.
       RETURN-P.
           RETURN SW
               AT END MOVE "Y" TO AT-END
               NOT AT END DISPLAY S-TXT
           END-RETURN.
       OUT-X.
           EXIT.
