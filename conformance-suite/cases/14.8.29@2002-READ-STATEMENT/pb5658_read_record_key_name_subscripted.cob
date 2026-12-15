      *>--- conformance-case
      *> id: pb5658_read_record_key_name_subscripted
      *> rules: [2002-SR-14.8.29.2-11, 2002-FMT-8.4.1.1.1,
      *>     2002-SR-8.4.1.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - the READ KEY phrase's operand: "Data-name-1 or
      *> record-key-name-1 may be qualified."
      *>   cite.py: OK  §2002:14.8.29.2 SR11
      *> A data-name-1 may carry the subscript a data-name-n includes
      *> (§2002:5.1.3), but a record-key-name is qualified only by its
      *> file-name (Format 6, qualified-record-key-name), and it names
      *> "a record key consisting of the concatenation of all
      *> occurrences of data-name-2", no data description entry. "If a
      *> subscript is specified, the data description entry describing
      *> qualified-data-name-1 ... shall contain an OCCURS clause", so a
      *> subscripted record-key-name is refused (COBOL2024) at 2002,
      *> as at 2014 and 2023, whose KEY phrase refuses every subscript.
      *>   cite.py: OK  §2002:8.4.1.1.1 Format 6
      *>   cite.py: OK  §2002:12.3.4.12.3 GR2
      *>   cite.py: OK  §2002:8.4.1.2.2 SR2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658RK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "P5658RK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS RKN SOURCE IS K1 K2.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 K1 PIC X(2).
          05 K2 PIC X(2).
          05 IX-D PIC X(4).
       PROCEDURE DIVISION.
           OPEN INPUT IXF
           MOVE "AB" TO K1
           MOVE "CD" TO K2
           READ IXF KEY IS RKN (1)
               INVALID KEY DISPLAY "INVALID"
           END-READ
           CLOSE IXF
           STOP RUN.
