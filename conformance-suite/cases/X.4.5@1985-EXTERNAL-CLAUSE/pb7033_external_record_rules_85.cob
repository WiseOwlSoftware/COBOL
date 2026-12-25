      *>--- conformance-case
      *> id: pb7033_external_record_rules_85
      *> rules: [1985-SR-X.4.5.3-1, 1985-SR-X.4.5.3-2, 1985-SR-X.4.5.3-3,
      *>     1985-GR-X.4.5.4-3, 1985-SR-X.4.3.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.5.3 SR1: the EXTERNAL clause "may be specified only
      *> in
      *> file description entries ... or in record description entries
      *> in
      *> the Working-Storage Section": EXT-FILE and EXT-A, EXT-B below.
      *> SR2: the data-names of the 01 entries that include EXTERNAL
      *> (EXT-A and EXT-B) differ. SR3: the VALUE clause is not used in
      *> the external entries, but "may be specified for condition-name
      *> entries associated with such data description entries": the 88
      *> EXT-A-ON carries VALUE "Y", and EXT-B-ON, on the entry with
      *> the EXTERNAL clause itself, VALUE "XYZ". §1985:X.4.3.3 SR5:
      *> each entry or record that contains or belongs to EXTERNAL has a data-name.
      *> §1985:X.4.5.4 GR3: "Use of the EXTERNAL clause does not imply
      *> that the associated file-name or data-name is a global name":
      *> PB7033-XB, contained in PB7033-XA, describes EXT-A, EXT-B and
      *> EXT-FILE itself, as it must, and then shares the one external
      *> object with the container.
      *> The legs fail if XB's copy of EXT-A is not the container's
      *> storage (XA would display ABCD, not WXYZ), if the external
      *> condition-name does not test the shared byte, or if the file
      *> written in XB is not read back in XA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-XA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB7033X1".
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL
           RECORD CONTAINS 5 CHARACTERS.
       01  EXT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EXT-A IS EXTERNAL.
           05  EXT-A-NAME  PIC X(4).
           05  EXT-A-STATE PIC X.
               88  EXT-A-ON VALUE "Y".
       01  EXT-B IS EXTERNAL PIC X(3).
           88  EXT-B-ON VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO EXT-A-NAME.
           MOVE "Y" TO EXT-A-STATE.
           MOVE "XYZ" TO EXT-B.
           OPEN OUTPUT EXT-FILE.
           CALL "PB7033-XB".
           CLOSE EXT-FILE.
           OPEN INPUT EXT-FILE.
           READ EXT-FILE AT END DISPLAY "XA FILE EMPTY".
           DISPLAY "XA READ " EXT-REC.
           CLOSE EXT-FILE.
           DISPLAY "XA SEES " EXT-A-NAME.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-XB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB7033X1".
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL
           RECORD CONTAINS 5 CHARACTERS.
       01  EXT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EXT-A IS EXTERNAL.
           05  EXT-A-NAME  PIC X(4).
           05  EXT-A-STATE PIC X.
               88  EXT-A-ON VALUE "Y".
       01  EXT-B IS EXTERNAL PIC X(3).
           88  EXT-B-ON VALUE "XYZ".
       PROCEDURE DIVISION.
       XB-PARA.
           DISPLAY "XB SEES " EXT-A-NAME " " EXT-B.
           IF EXT-A-ON
               DISPLAY "XB ON"
           END-IF.
           IF EXT-B-ON
               DISPLAY "XB B ON"
           END-IF.
           MOVE "WXYZ" TO EXT-A-NAME.
           MOVE "FILE1" TO EXT-REC.
           WRITE EXT-REC.
           EXIT PROGRAM.
       END PROGRAM PB7033-XB.
       END PROGRAM PB7033-XA.
