      *>--- conformance-case
      *> id: pb7522-assign-using-function-subscript
      *> rules: [GR-12.4.5.3-3, SR-12.4.5.2-7, SR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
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
      *> kb/Work PB7522 - the ASSIGN clause's USING data-name-1 written
      *> with a data-name subscript names the element the subscript
      *> selects at each OPEN. The operand is a user-defined word
      *> "including qualification and subscripting if needed", and the
      *> clause's one operand rule refuses no subscript.
      *>   cite.py: OK  §2023:5.2.4, §2023:12.4.5.2 SR7
      *>   cite.py: OK  §2002:5.1.3, §2002:12.3.4.2 SR8
      *> The association is an act of the statement: the file connector
      *> "is associated with a physical file identified by the content
      *> of the data item referenced by data-name-1 in the runtime
      *> element that executes the OPEN, SORT, or MERGE statement", and
      *> item identification is the first step of evaluating the
      *> identifier, so FN (I) is the element I selects at that OPEN.
      *>   cite.py: OK  §2023:12.4.5.3 GR3, §2002:12.3.4.3 GR3
      *>   cite.py: OK  §2014:12.4.4.3 GR3
      *> The content's meaning is the implementor's (§2023:12.4.5.3
      *> GR4), so the test is not portable.
      *>
      *> Derived. With I = 1 the first OPEN OUTPUT associates SQF with
      *> FN (1) and writes ONE there; with I = 2 the second associates
      *> it with FN (2) and writes TWO there. Reading back: I = 1 reads
      *> ONE (1 ONE); I = 2 reads TWO (2 TWO). With I = 1 the file is
      *> opened, then I is set to 2 before the READ: the association was
      *> made at the OPEN, so the READ still reads ONE (3 ONE). A
      *> subscript read once, when the program starts, would write both
      *> records to one file and read TWO twice or ONE twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522AV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN USING FN (FUNCTION MOD (I, 10))
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  FN-TAB.
           05  FN PIC X(12) OCCURS 3 TIMES.
       01  FS PIC XX.
       01  I  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "P7522A1.DAT" TO FN (1)
           MOVE "P7522A2.DAT" TO FN (2)
           MOVE "P7522A3.DAT" TO FN (3)
           OPEN OUTPUT SQF
           MOVE "ONE" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
           MOVE 2 TO I
           OPEN OUTPUT SQF
           MOVE "TWO" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
           MOVE 1 TO I
           PERFORM READ-ONE
           MOVE 2 TO I
           PERFORM READ-ONE
           MOVE 1 TO I
           OPEN INPUT SQF
           MOVE 2 TO I
           READ SQF AT END DISPLAY "END" END-READ
           DISPLAY "3 " SQ-REC
           CLOSE SQF
           STOP RUN.
       READ-ONE.
           OPEN INPUT SQF
           READ SQF AT END DISPLAY "END" END-READ
           DISPLAY I " " SQ-REC
           CLOSE SQF.
