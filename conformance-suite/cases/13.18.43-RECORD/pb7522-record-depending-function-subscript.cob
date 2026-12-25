      *>--- conformance-case
      *> id: pb7522-record-depending-function-subscript
      *> rules: [GR-13.18.43.4-13, GR-13.18.43.4-15, SR-13.18.43.3-6,
      *>     SR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7522 - the clause's subscript is written as a
      *> function-identifier, FUNCTION MOD (V, 10), where the source
      *> test writes V. A subscript is an arithmetic expression
      *> (§2002:8.4.1.2.1), and an arithmetic expression may be an
      *> identifier referencing a numeric data item (§2002:8.8.1 p1),
      *> which a numeric function-identifier is. The subscript is
      *> evaluated where the clause identifies its operand, each time,
      *> as the data-name V was: V holds one digit, so MOD (V, 10) is V
      *> and every line below is the source test's.
      *> cite.py: OK  §2002:8.4.1.2.1, §2002:8.8.1 p1
      *>
      *> kb/Work PB7522 - the RECORD clause's DEPENDING ON data-name-1
      *> written with a data-name subscript names the element the
      *> subscript selects at each statement that reads or sets the
      *> record length. The operand is a user-defined word "including
      *> qualification and subscripting if needed", and the clause's
      *> one operand rule refuses no subscript.
      *>   cite.py: OK  §2023:5.2.4, §2023:13.18.43.3 SR6
      *>   cite.py: OK  §2002:5.1.3, §2002:13.16.41.2 SR5
      *> "During the execution of a RELEASE, REWRITE, or WRITE
      *> statement, the number of bytes in the record is determined ...
      *> by the content of the data item referenced by data-name-1"
      *> (GR13a), and "after the successful execution of a READ or
      *> RETURN statement for the file, the contents of the data item
      *> referenced by data-name-1 will indicate the number of bytes in
      *> the record just read" (GR15).
      *>   cite.py: OK  §2023:13.18.43.4 GR13, §2023:13.18.43.4 GR15
      *>   cite.py: OK  §2014:13.18.43.3 GR13, §2014:13.18.43.3 GR15
      *>   cite.py: OK  §2002:13.16.41.3 GR13, §2002:13.16.41.3 GR15
      *>
      *> Derived. LN (1) = 3, LN (2) = 5. The first WRITE, with I = 1,
      *> writes 3 bytes, ABC; the second, with I = 2, writes 5, ABCDE.
      *> LN-TAB is zeroed. The first READ, with I = 3, stores 3 into
      *> LN (3): R1 003 ABC. The second READ, with I = 1, stores 5 into
      *> LN (1): R2 503 ABCDE. Each record is displayed through the
      *> length just stored, so the bytes beyond it are not shown. A
      *> subscript read once would write both records with one length
      *> and store both lengths into one element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522RV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7522-record-depending.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF RECORD IS VARYING IN SIZE FROM 1 TO 8
               DEPENDING ON LN (FUNCTION MOD (I, 10)).
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  LN-TAB.
           05  LN PIC 9 OCCURS 3 TIMES.
       01  I  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO LN (1)
           MOVE 5 TO LN (2)
           MOVE 0 TO LN (3)
           OPEN OUTPUT SQF
           MOVE "ABCDEFGH" TO SQ-REC
           WRITE SQ-REC
           MOVE "ABCDEFGH" TO SQ-REC
           MOVE 2 TO I
           WRITE SQ-REC
           CLOSE SQF
           MOVE ZERO TO LN-TAB
           OPEN INPUT SQF
           MOVE 3 TO I
           READ SQF AT END DISPLAY "END" END-READ
           DISPLAY "R1 " LN-TAB " " SQ-REC (1:LN (3))
           MOVE 1 TO I
           READ SQF AT END DISPLAY "END" END-READ
           DISPLAY "R2 " LN-TAB " " SQ-REC (1:LN (1))
           CLOSE SQF
           STOP RUN.
