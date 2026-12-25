      *>--- conformance-case
      *> id: open_extend_indexed_after_the_highest_key
      *> rules: [1985-GR-IX.4.4.4-11, 2002-GR-14.8.26.3-13,
      *>    2014-GR-14.9.26.3-13, GR-14.9.27.4-15]
      *> accept: {from: 85}
      *> requires: [A.3-31, A.3-32, A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR11: "The last logical record for an indexed
      *> file is the currently existing record with the highest prime
      *> key value." (§2023:14.9.27.4 GR15, §2014:14.9.26.3 GR13,
      *> §2002:14.8.26.3 GR13 the same.) FDY, in the dynamic access
      *> mode, writes the key 30 and then the key 10. FSQ is a second
      *> file-name of the same file, in the sequential access mode.
      *> After OPEN EXTEND the first record must have "a prime record
      *> key whose value is greater than the highest prime record key
      *> value existing in the file" (§1985:IX.4.9.4 GR14): 20 is an
      *> invalid key, status 21, and 40 is written. A compiler that
      *> takes the record written last, as for a sequential file,
      *> compares with 10 and writes 20.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M901IEX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FDY ASSIGN TO "m901iex.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS D-KEY.
           SELECT FSQ ASSIGN TO "m901iex.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS S-KEY
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FDY.
       01  D-REC.
           05  D-KEY PIC XX.
           05  D-DATA PIC X(3).
       FD  FSQ.
       01  S-REC.
           05  S-KEY PIC XX.
           05  S-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-ST PIC XX VALUE "--".
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FDY.
           MOVE "30OLD" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "30 NOT WRITTEN".
           MOVE "10OLD" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "10 NOT WRITTEN".
           CLOSE FDY.
           OPEN EXTEND FSQ.
           MOVE "20NEW" TO S-REC.
           WRITE S-REC INVALID KEY DISPLAY "20 IS INVALID".
           DISPLAY "20 " W-ST.
           MOVE "40NEW" TO S-REC.
           WRITE S-REC INVALID KEY DISPLAY "40 IS INVALID".
           DISPLAY "40 " W-ST.
           CLOSE FSQ.
           OPEN INPUT FSQ.
           PERFORM READ-P UNTIL AT-END = "Y".
           CLOSE FSQ.
           STOP RUN.
       READ-P.
           READ FSQ AT END MOVE "Y" TO AT-END.
           IF AT-END = "N"
               DISPLAY S-KEY " " S-DATA.
