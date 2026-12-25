      *>--- conformance-case
      *> id: r85-report-file-entry-without-optional-words
      *> rules: [1985-FMT-XIII.2.3.2, 1985-FMT-XIII.2.4.2]
      *> accept: [85]
      *> requires: [A.4.11, multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.2, the file control entry of a report file: the
      *> words TO, IS, CHARACTER, MODE and FILE are not underlined, so
      *> they may be left out. §1985:XIII.2.4.2: the words TAPE and
      *> CONTAINS of the MULTIPLE FILE clause are not underlined either.
      *> The entry of PRT and the clause leave out each of them. The FILE
      *> STATUS item is 00 after the OPEN and after the CLOSE. The record
      *> delimiter SUITE-RECORD-DELIMITER is an implementor-name
      *> (§1985:VII.2.8.2). Fails if one of the words is asked for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7EFOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN "R7EFOW.TXT"
               SEQUENTIAL
               RECORD DELIMITER SUITE-RECORD-DELIMITER
               ACCESS SEQUENTIAL
               STATUS WS-STAT.
       I-O-CONTROL.
           MULTIPLE FILE PRT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT RECORD CONTAINS 1 TO 80 CHARACTERS
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "??".
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           DISPLAY "OPEN " WS-STAT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "CLOSE " WS-STAT.
           STOP RUN.
