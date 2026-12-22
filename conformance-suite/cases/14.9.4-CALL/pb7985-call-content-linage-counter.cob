      *>--- conformance-case
      *> id: pb7985-call-content-linage-counter
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7985. "LINAGE-COUNTER references a temporary
      *> unsigned integer data item" (§2023:8.4.3.14.4 GR1), which no
      *> section defines. "Identifier-2 shall reference an
      *> address-identifier or a data item defined in the file,
      *> working-storage, local-storage, or linkage section"
      *> (§2023:14.9.4.3 SR3, §2014:14.9.4.2 SR3; §2002:14.8.4.2 SR3
      *> has the communication section too). The sentence has no BY
      *> phrase as its condition, and identifier-2 is the BY CONTENT
      *> operand of the CALL that names no prototype. Expected:
      *> COBOL1677. The program-prototype CALL passes it as
      *> identifier-4 (pb7985_call_content_no_section_operands).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7985d.dat".
           SELECT G ASSIGN TO "pb7985dg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       FD G LINAGE IS 20 LINES.
       01 G-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD R1 PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC 999 SOURCE N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F G.
           INITIATE R1.
           CALL "PB7985DS" USING BY CONTENT LINAGE-COUNTER.
           TERMINATE R1.
           CLOSE F G.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985DS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
       SUB-PARA.
           DISPLAY L.
           EXIT PROGRAM.
       END PROGRAM PB7985DS.
       END PROGRAM PB7985D.
