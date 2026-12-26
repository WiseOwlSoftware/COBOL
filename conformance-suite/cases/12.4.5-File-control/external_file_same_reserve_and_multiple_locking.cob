      *>--- conformance-case
      *> id: external_file_same_reserve_and_multiple_locking
      *> rules: [GR-12.4.5.3-1, 2014-GR-12.4.4.3-1, 2002-GR-12.3.4.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.3 GR1 (§2023:12.4.5.3 GR1, §2002:12.3.4.3 GR1):
      *> "all file control entries in the run unit that reference this
      *> file connector shall have" d) "The same value for integer-1 in
      *> the RESERVE clause" and l) "The same lock mode and the same
      *> choice of either single record locking or multiple record
      *> locking."
      *> Two programs describe one external file connector with RESERVE
      *> 2 AREAS and with multiple record locking. The second closes
      *> the file that the first opened and reads its record.
      *> Fails if entries that agree on these clauses are taken for
      *> different.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTRSVM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "EXTRSVM.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EK
               RESERVE 2 AREAS
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT EF
           MOVE "KEY1DAT1" TO ER
           WRITE ER
           CALL "EXTRSVM2"
           STOP RUN.
       END PROGRAM EXTRSVM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTRSVM2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "EXTRSVM.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EK
               RESERVE 2 AREAS
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           CLOSE EF
           OPEN INPUT EF
           READ EF NEXT
           DISPLAY ED
           CLOSE EF
           EXIT PROGRAM.
       END PROGRAM EXTRSVM2.
