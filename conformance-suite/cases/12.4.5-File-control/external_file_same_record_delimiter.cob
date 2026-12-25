      *>--- conformance-case
      *> id: external_file_same_record_delimiter
      *> rules: [GR-12.4.5.3-1, 2014-GR-12.4.4.3-1, 2002-GR-12.3.4.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-26]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.3 GR1 (§2023:12.4.5.3 GR1, §2002:12.3.4.3 GR1):
      *> "all file control entries in the run unit that reference this
      *> file connector shall have" c) "Either the STANDARD-1 phrase or
      *> a consistent value of feature-name-1 in the RECORD DELIMITER
      *> clause."
      *> Two programs describe one external file connector for
      *> variable-length records, both with the STANDARD-1 phrase.
      *> Neither opens the file, for with STANDARD-1 its medium is a
      *> magnetic tape (§2014:12.4.4.10.3 GR2).
      *> Fails if two entries with the same RECORD DELIMITER clause are
      *> taken for different.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTDELM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "EXTDELM.DAT"
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL
          RECORD IS VARYING FROM 4 TO 8.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST"
           CALL "EXTDELM2"
           STOP RUN.
       END PROGRAM EXTDELM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTDELM2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "EXTDELM.DAT"
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL
          RECORD IS VARYING FROM 4 TO 8.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SECOND"
           EXIT PROGRAM.
       END PROGRAM EXTDELM2.
