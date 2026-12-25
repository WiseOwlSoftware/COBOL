      *>--- conformance-case
      *> id: pb9216_torn_record
      *> rules: [GR-9.1.13.4-1, GR-9.1.13.6-1, GR-14.9.27.4-10,
      *>     GR-14.9.51.4-18, GR-9.1.13.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> A sequential file that ends inside a record (kb/Work PB9215,
      *> PB9216; docs/conformance/7/DOC-A.1-129.md). WiseOwl COBOL's
      *> medium: a fixed-length record is its bytes, a variable-length
      *> record a 4-byte length, low byte first, and its bytes.
      *>
      *> §2023:9.1.13.4 GR1 gives 10 where "no next or prior logical
      *> record exists in the physical file". The second length below
      *> names more bytes than the file holds: that is no end of the
      *> file, and no rule names the condition, so it is 30
      *> (§2023:9.1.13.6 GR1, "no further information is available").
      *> §2023:14.9.51.4 GR18: under EXTEND the first record written "is
      *> the successor of the last record in the physical file"; a file
      *> that ends in part of a record has none, and the OPEN is
      *> unsuccessful: 30 for VAR, the status of its READ (the framing
      *> agrees with the description, the file is damaged), and 39 for
      *> SEV, whose record length the size of the file contradicts
      *> (§2023:9.1.13.6 GR7).
      *>
      *> Why each leg can fail:
      *>  V-READ  - 10 for the second READ hides the rest of the file.
      *>  V-SORT, V-MERGE - the USING file's READ is that READ: the
      *>            declarative runs with 30, not a silent short file.
      *>            The statement ends there. A SORT closes the file
      *>            (§2023:14.9.40.4 GR9 a); after a MERGE the program
      *>            does.
      *>  V-EXT   - 00 appends after bytes that no READ passes.
      *>  F-EXT   - 00 appends after the fraction: each later record
      *>            is read shifted.
      *>  F-IN    - INPUT stays 00 and the partial record is 04
      *>            (§2023:9.1.13.2 GR3); the file has its 18 bytes, so
      *>            the refused EXTEND wrote nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9216TR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RAW ASSIGN TO "PB9216TR.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT VAR ASSIGN TO "PB9216TR.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS VS.
           SELECT SEV ASSIGN TO "PB9216TR.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT GOOD ASSIGN TO "PB9216TG.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT OUTF ASSIGN TO "PB9216TO.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT SW ASSIGN TO "PB9216TS.dat".
       DATA DIVISION.
       FILE SECTION.
       FD RAW.
       01 RAW-REC PIC X(9).
       FD VAR RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           DEPENDING ON VL.
       01 VAR-REC PIC X(20).
       FD SEV.
       01 SEV-REC PIC X(7).
       FD GOOD RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           DEPENDING ON VL.
       01 GOOD-REC PIC X(20).
       FD OUTF.
       01 OUT-REC PIC X(20).
       SD SW RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
       01 SW-REC.
          05 SW-KEY PIC X.
          05 FILLER PIC X(19).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 VS PIC XX.
       01 VL PIC 99.
       01 LEG PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON VAR.
       D1P.
           DISPLAY LEG " DECLARATIVE " VS.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT RAW
           MOVE X"0500000048454C4C4F" TO RAW-REC
           WRITE RAW-REC
           MOVE X"0500007F574F524C44" TO RAW-REC
           WRITE RAW-REC
           CLOSE RAW
           OPEN OUTPUT GOOD
           MOVE 5 TO VL
           MOVE "ALPHA" TO GOOD-REC
           WRITE GOOD-REC
           CLOSE GOOD

           MOVE "V-READ" TO LEG
           OPEN INPUT VAR
           DISPLAY LEG " OPEN " VS
           READ VAR
           DISPLAY LEG " 1 " VS " " VAR-REC(1:5)
           READ VAR
               AT END DISPLAY LEG " AT END"
           END-READ
           DISPLAY LEG " 2 " VS
           CLOSE VAR

           MOVE "V-SORT" TO LEG
           SORT SW ON ASCENDING KEY SW-KEY
               USING VAR GIVING OUTF
           MOVE "V-MERGE" TO LEG
           MERGE SW ON ASCENDING KEY SW-KEY
               USING VAR GOOD GIVING OUTF
           CLOSE VAR

           MOVE "V-EXT" TO LEG
           OPEN EXTEND VAR
           DISPLAY LEG " " VS

           OPEN EXTEND SEV
           DISPLAY "F-EXT " FS

           OPEN INPUT SEV
           DISPLAY "F-IN OPEN " FS
           READ SEV
           DISPLAY "F-IN 1 " FS
           READ SEV
           DISPLAY "F-IN 2 " FS
           READ SEV
           DISPLAY "F-IN 3 " FS " " SEV-REC(1:4)
           READ SEV
           DISPLAY "F-IN 4 " FS
           CLOSE SEV
           STOP RUN.
       END PROGRAM PB9216TR.
