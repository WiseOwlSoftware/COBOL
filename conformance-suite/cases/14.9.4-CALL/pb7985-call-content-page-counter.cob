      *>--- conformance-case
      *> id: pb7985-call-content-page-counter
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7985. "PAGE-COUNTER and LINE-COUNTER reference
      *> temporary unsigned integer data items" (§2023:8.4.3.15.4 GR1),
      *> which no section defines. "Identifier-2 shall reference an
      *> address-identifier or a data item defined in the file,
      *> working-storage, local-storage, or linkage section"
      *> (§2023:14.9.4.3 SR3, §2014:14.9.4.2 SR3; §2002:14.8.4.2 SR3
      *> has the communication section too). The sentence has no BY
      *> phrase as its condition, and identifier-2 is the BY CONTENT
      *> operand of the CALL that names no prototype. At 85 SR3 has the
      *> File, Working-Storage, Communication and Linkage Sections
      *> (§1985:X.5.2.3) and the counter is generated for a report
      *> description entry of the Report Section (§1985:XIII.1.2).
      *> Expected: COBOL1677. The program-prototype CALL passes it as
      *> identifier-4 (pb7985_call_content_no_section_operands).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7985c.dat".
           SELECT G ASSIGN TO "pb7985cg.dat".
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
           CALL "PB7985CS" USING BY CONTENT PAGE-COUNTER.
           TERMINATE R1.
           CLOSE F G.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
       SUB-PARA.
           DISPLAY L.
           EXIT PROGRAM.
       END PROGRAM PB7985CS.
       END PROGRAM PB7985C.
