      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-9-2
      *> rules: [2014-GR-14.9.36.3-9, 2014-GR-14.9.36.3-12,
      *>    2002-GR-14.8.36.3-8, 2002-GR-14.8.36.3-11, GR-14.9.40.4-9,
      *>    GR-14.9.40.4-12, 1985-GR-XI.4.4.4-6, 1985-GR-XI.4.4.4-9]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR9 a) (§2002:14.8.36.3 GR8 a), §2023:14.9.40.4
      *> GR9 a)): "When this phase terminates, the file referenced by
      *> file-name-2 is not in an open mode." GR12 c) (GR11 c), GR12
      *> c)): "This termination is performed before the file referenced
      *> by file-name-1 is sequenced by the SORT statement."
      *> The output procedure, which runs in the last phase, opens the
      *> USING file U: status 00. A file in an open mode would give 41.
      *> Fails if the USING files are closed when the SORT statement
      *> ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR12C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "GR12CW.TMP".
           SELECT U ASSIGN TO "GR12CU.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       FD U.
       01 UR PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT U
           MOVE "A" TO UR
           WRITE UR
           CLOSE U
           SORT SW ON ASCENDING KEY SR
               USING U
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       SHOW SECTION.
       SHOW-P.
           MOVE "??" TO FS
           OPEN INPUT U
           DISPLAY "OPEN=" FS
           CLOSE U
           RETURN SW
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY SR
           END-RETURN.
