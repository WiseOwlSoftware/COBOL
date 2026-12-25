      *>--- conformance-case
      *> id: suite02_external_as_on_a_relative_file
      *> rules: [FMT-13.4.5.2, 2014-FMT-13.4.4.1, 2002-FMT-13.3.4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.2 format 2 (§2014:13.4.4.1 and §2002:13.3.4.1 the
      *> same): IS EXTERNAL AS literal-1 in the entry of a relative
      *> file. The two programs name the file FA and FB and give it one
      *> externalized name, so they have one file connector
      *> (§2023:13.18.22.4 GR1): R7BEXB writes the record while the
      *> file is open by the OPEN statement of R7BEXA. Fails if the
      *> phrase is refused, or if FB is another file, which is not
      *> open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BEXA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "R7BEXT.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  FA IS EXTERNAL AS "R7BEXT".
       01  FA-R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA
           CALL "R7BEXB"
           CLOSE FA
           OPEN INPUT FA
           READ FA AT END DISPLAY "NO RECORD" END-READ
           DISPLAY FA-R
           CLOSE FA
           STOP RUN.
       END PROGRAM R7BEXA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BEXB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "R7BEXT.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  FB EXTERNAL AS "R7BEXT".
       01  FB-R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "FROM" TO FB-R
           WRITE FB-R
           GOBACK.
       END PROGRAM R7BEXB.
