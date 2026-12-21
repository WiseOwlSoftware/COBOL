      *>--- conformance-case
      *> id: pb7522-file-status-function-subscript-2002
      *> rules: [2002-FMT-12.3.4.7.1, 2002-SR-12.3.4.7.2-1, 2002-GR-12.3.4.7.3-1,
      *>    2002-GR-8.4.1.2.3-1, 2002-GR-14.5.4-2]
      *> accept: [2002]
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
      *> kb/Work PB7510 - at COBOL-2002 the FILE STATUS operand may be
      *> subscripted by a data-name or an arithmetic expression, and
      *> each input-output statement stores its I-O status into the
      *> element the subscript names when the statement executes.
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed" (§2002:5.1.3), and
      *> §2002:12.3.4.7.2 SR1 says only "Data-name-1 may be qualified."
      *> §2002:12.3.4.7.3 GR1: "the data item referenced by data-name-1
      *> is updated to contain the value of the I-O status for the file
      *> connector referenced by the subject of the entry when the I-O
      *> status associated with that file connector is updated as a
      *> result of an input-output statement", and §2002:14.5.4 p2:
      *> "item identification is done for an identifier as the first
      *> step in the evaluation of that identifier", so FS (I) names
      *> FS of the value I holds when that statement executes.
      *> cite.py: OK  §2002:12.3.4.7.3 GR1, §2002:14.5.4 p2
      *>
      *> Derived. FS-TAB is set to dashes, so an element no statement
      *> stored into shows "--". OPEN OUTPUT with I = 1, WRITE with
      *> I = 2 and CLOSE with I = 3 each succeed ("00", §2002:9.1.12.1)
      *> into FS (1), FS (2), FS (3): W 000000--. With FS-TAB reset,
      *> OPEN INPUT with I = 4 stores "00" in FS (4); READ with I = 1
      *> makes AAAA available, "00" in FS (1): D AAAA; READ with I = 2
      *> finds no next record: "10" (§2002:9.1.12.3 GR1a) in FS (2), and
      *> the AT END phrase displays END: R 0010--00. CLOSE with I = 3
      *> stores "00" in FS (3): C 00100000. The second file is not
      *> present, and its FILE STATUS names FS (I + 1): with FS-TAB
      *> reset and I = 2, OPEN INPUT fails with "35" (§2002:9.1.12.5
      *> GR4) in FS (3), and its USE procedure displays the table:
      *> USE ----35--. A status of the 3 class is a fatal exception
      *> condition and whether the run unit continues after the USE
      *> procedure is the implementor's (§2002:9.1.12 p3), so the USE
      *> procedure ends the run unit itself. A status stored into any
      *> other element, or into the element the subscript named when an
      *> earlier statement ran, shows in one of these lines.
      *> cite.py: OK  §2002:9.1.12.3 GR1a, §2002:9.1.12.5 GR4,
      *>    §2002:9.1.12 p3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7510FS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7510-file-status-varying.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS (FUNCTION MOD (I, 10)).
           SELECT ABSENT-F ASSIGN TO "pb7510-file-status-absent.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS (FUNCTION MOD (I + 1, 10)).
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC PIC X(4).
       FD  ABSENT-F.
       01  AB-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-TAB.
           05  FS PIC XX OCCURS 4 TIMES.
       01  I  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ABSENT-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON ABSENT-F.
       ABSENT-PARA.
           DISPLAY "USE " FS-TAB
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           MOVE ALL "-" TO FS-TAB
           OPEN OUTPUT SQF
           MOVE 2 TO I
           MOVE "AAAA" TO SQ-REC
           WRITE SQ-REC
           MOVE 3 TO I
           CLOSE SQF
           DISPLAY "W " FS-TAB
           MOVE ALL "-" TO FS-TAB
           MOVE 4 TO I
           OPEN INPUT SQF
           MOVE 1 TO I
           READ SQF AT END DISPLAY "END" END-READ
           DISPLAY "D " SQ-REC
           MOVE 2 TO I
           READ SQF AT END DISPLAY "END" END-READ
           DISPLAY "R " FS-TAB
           MOVE 3 TO I
           CLOSE SQF
           DISPLAY "C " FS-TAB
           MOVE ALL "-" TO FS-TAB
           MOVE 2 TO I
           OPEN INPUT ABSENT-F
           STOP RUN.
