      *>--- conformance-case
      *> id: pb7034_open_attribute_conflict_85
      *> rules: [1985-GR-XIII.4.5.4-6]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.4.5.4 GR6 - an OPEN whose file attributes
      *> conflict with the fixed attributes of the file is
      *> unsuccessful, and the implementor defines which fixed file
      *> attributes are validated.
      *> DERIVATION. PRT1 creates the file with records of 20
      *> characters and is closed. PRT2 names the same file with
      *> records of 30 characters and is opened EXTEND. Whether the
      *> record length is one of the fixed file attributes the
      *> implementor validates is the implementor's definition (GR6),
      *> so both outcomes are conforming: I-O status 00 (no conflict
      *> detected; the report is then written and closed) or I-O
      *> status 39 (clause VII.1.3.5 GRL2.3f: the OPEN is unsuccessful
      *> because of a conflict between the fixed file attributes and
      *> those specified in the program). The test displays the first
      *> status, that of OPEN OUTPUT PRT1, 00 (the creation conflicts
      *> with nothing), and whether the second is one of the two.
      *> clause XIII.4.5.4 GR18 (record sizes are established when the
      *> file is created) is the rule the second OPEN strains; that
      *> two names assigned to one literal reach one file is the
      *> implementor's meaning of the literal (clause XIII.2.3.3 SR3),
      *> which the test assumes.
      *> Fails to translate if RECORD CONTAINS or two files assigned
      *> to one name are refused; or with any other second status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "PB7034O.RPT"
               FILE STATUS IS ST1.
           SELECT PRT2 ASSIGN TO "PB7034O.RPT"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 RECORD CONTAINS 20 CHARACTERS
           REPORT IS R1.
       FD  PRT2 RECORD CONTAINS 30 CHARACTERS
           REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(20) VALUE "TWENTY CHARACTERS 01".
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(30) VALUE "THIRTY CHARS 0123456789 ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT1.
           DISPLAY "OPEN " ST1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT1.
           OPEN EXTEND PRT2.
           IF ST2 = "00"
               INITIATE R2
               GENERATE D2
               TERMINATE R2
               CLOSE PRT2
           END-IF.
           IF ST2 = "00" OR ST2 = "39"
               DISPLAY "EXTEND ACCEPTED"
           ELSE
               DISPLAY "EXTEND UNEXPECTED " ST2
           END-IF.
           STOP RUN.
