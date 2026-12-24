      *>--- conformance-case
      *> id: pb9215_extend_open_line
      *> rules: [GR-14.9.51.4-18, GR-14.9.27.4-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> OPEN EXTEND of a line sequential file whose last line has no
      *> line delimiter (kb/Work PB9215). The file is written through a
      *> record sequential description, whose records are plain bytes on
      *> WiseOwl COBOL's medium (docs/conformance/7/DOC-A.1-129.md).
      *>
      *> §2023:9.1.7.2: a record of a line sequential file is the
      *> characters up to the following line delimiter "or the end of
      *> file if no line delimiter is present", so ONETWO is a record.
      *> §2023:14.9.51.4 GR18: the first record written "is the successor
      *> of the last record in the physical file".
      *>
      *> Why each leg can fail:
      *>  A - an EXTEND that writes nothing leaves one record, ONETWO.
      *>  B - without the missing delimiter THREE continues ONETWO's
      *>      line: ONETWOTHREE, and FOUR is record 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9215OL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RAW ASSIGN TO "PB9215OL.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT LIN ASSIGN TO "PB9215OL.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RAW.
       01 RAW-REC PIC X(3).
       FD LIN.
       01 LIN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 LEG PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RAW
           MOVE "ONE" TO RAW-REC
           WRITE RAW-REC
           MOVE "TWO" TO RAW-REC
           WRITE RAW-REC
           CLOSE RAW
           OPEN EXTEND LIN
           DISPLAY "EXTEND " FS
           CLOSE LIN
           MOVE "A" TO LEG
           PERFORM SHOW-FILE
           OPEN EXTEND LIN
           MOVE "THREE" TO LIN-REC
           WRITE LIN-REC
           DISPLAY "WRITE " FS
           MOVE "FOUR" TO LIN-REC
           WRITE LIN-REC
           CLOSE LIN
           MOVE "B" TO LEG
           PERFORM SHOW-FILE
           STOP RUN.
       SHOW-FILE.
           OPEN INPUT LIN
           READ LIN
           PERFORM UNTIL FS NOT = "00"
               DISPLAY LEG " " LIN-REC
               READ LIN
           END-PERFORM
           DISPLAY LEG " " FS
           CLOSE LIN.
       END PROGRAM PB9215OL.
