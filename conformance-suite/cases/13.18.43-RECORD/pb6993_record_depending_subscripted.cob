      *>--- conformance-case
      *> id: pb6993_record_depending_subscripted
      *> rules: [SR-13.18.43.3-6, GR-13.18.43.4-13, GR-13.18.43.4-15,
      *>     SR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6984, PB6993 - the RECORD clause's DEPENDING ON
      *> data-name-1 takes a subscript from COBOL-2002 on. A data-name-n
      *> operand is "User-defined word, including qualification and
      *> subscripting if needed".
      *>   cite.py: OK  §2023:5.2.4
      *> The clause's one rule on the operand refuses no subscript:
      *> "Data-name-1 shall describe an elementary unsigned integer in
      *> the working-storage, local-storage, or linkage section."
      *>   cite.py: OK  §2023:13.18.43.3 SR6
      *>   cite.py: OK  §2014:13.18.43.2 SR5
      *>   cite.py: OK  §2002:13.16.41.2 SR5
      *> A table element reference shall be subscripted.
      *>   cite.py: OK  §2023:8.4.2.3.3 SR5
      *> The subscripts are integer literals (docs/conformance,
      *> D-CLAUSE-SUBSCRIPT).
      *>
      *> GR13a: the number of bytes a WRITE sends is given "by the
      *> content of the data item referenced by data-name-1".
      *>   cite.py: OK  §2023:13.18.43.4 GR13a
      *> GR15: after a READ "the contents of the data item referenced by
      *> data-name-1 will indicate the number of bytes in the record just
      *> read".
      *>   cite.py: OK  §2023:13.18.43.4 GR15
      *>
      *> Derived: R-LEN (2) is 3 and R-LEN (1) is 9 at the WRITE, so the
      *> record holds the 3 bytes "ABC". R-LEN (2) is zeroed before the
      *> READ, which sets it to 3 again; R-LEN (1) keeps 9. A length
      *> taken from R-LEN (1) would write 9 bytes and read back 09.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993RD.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (2).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 LENS.
          05 R-LEN PIC 9(2) OCCURS 2.
       01  R-LEN-E1 PIC Z9.
       01  R-LEN-E2 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9 TO R-LEN (1)
           MOVE 3 TO R-LEN (2)
           OPEN OUTPUT V-F
           MOVE "ABCDEFGHI" TO V-R
           WRITE V-R
           CLOSE V-F
           MOVE 0 TO R-LEN (2)
           OPEN INPUT V-F
           READ V-F
               AT END DISPLAY "NO RECORD"
           END-READ
           MOVE R-LEN (2) TO R-LEN-E1
           MOVE R-LEN (1) TO R-LEN-E2
           DISPLAY R-LEN-E1 " " R-LEN-E2 " " V-R (1:R-LEN (2))
           CLOSE V-F
           STOP RUN.
