      *>--- conformance-case
      *> id: rw85-open-output-of-an-existing-file
      *> rules: [1985-GR-XIII.4.5.4-1, 1985-GR-XIII.4.5.4-14]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.4 GR14: "The successful execution of an OPEN
      *> statement with the OUTPUT phrase creates the file. After the
      *> successful creation of a file, that file contains no data
      *> records." GR1: OPEN OUTPUT of a file that is available is a
      *> normal open, and the file has no records then. A report is
      *> written to the file, and it is read: it has data. The file is
      *> opened OUTPUT and closed again with no report, and the first
      *> READ is at end. Fails if the lines of the report are still
      *> there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AB04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AB04.TXT".
           SELECT CHK ASSIGN TO "SE85AB04.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-FIRST.
           OPEN OUTPUT PRT.
           CLOSE PRT.
           PERFORM READ-FIRST.
           STOP RUN.
       READ-FIRST.
           OPEN INPUT CHK.
           READ CHK
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "A RECORD"
           END-READ.
           CLOSE CHK.
