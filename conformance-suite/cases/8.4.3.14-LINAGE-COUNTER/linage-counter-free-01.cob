*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1153_counter_register_byte_length
*> rules: [GR-8.4.3.14.4-1, GR-8.4.3.15.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1153 - FUNCTION BYTE-LENGTH (a COBOL-2002 function) of a
      *> counter register. ISO 15.14.3 r1 admits "a data item of any class or
      *> category", and LINAGE-COUNTER / PAGE-COUNTER are data items
      *> (8.4.3.14.4 GR1, 8.4.3.15.4 GR1). Their implicit description is
      *> (docs/CONFORMANCE.md, the counter registers' declared description)
      *> PIC 9(d) USAGE DISPLAY for LINAGE-COUNTER, d bytes (2 for LINAGE IS 20
      *> LINES), and an unsigned 32-bit binary integer for the report counters,
      *> 4 bytes (kb/Work PB1746). The COBOL-85 witness of the same description is
      *> conformance:cases/8.4.3.14-LINAGE-COUNTER/pb1153_counter_register_character_image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1153CBL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1153blpf.txt".
           SELECT RPTF ASSIGN TO "pb1153brpt.txt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 20 LINES.
       01 P-REC PIC X(10).
       FD RPTF REPORT IS R1.
       REPORT SECTION.
       RD R1 PAGE LIMIT 10 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "LNC-BYTES=" FUNCTION BYTE-LENGTH(LINAGE-COUNTER).
           DISPLAY "PC-BYTES=" FUNCTION BYTE-LENGTH(PAGE-COUNTER).
           GOBACK.
END PROGRAM PB1153CBL.
*>--- test
*> id: pb1431-linage-counter-report-present-when
*> rules: [SR-8.4.3.14.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1431 - 8.4.3.14.3 SR1: "LINAGE-COUNTER may be referenced only in procedure division statements."
      *> A PRESENT WHEN condition (13.18.41, COBOL-2002 and later) is a data division entry, so
      *> PRESENT WHEN LINAGE-COUNTER > 1 is refused; before, it bound and compared the live counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1431PWH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1431pwh.lst".
           SELECT RPT-F ASSIGN TO "pb1431pwh.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 5 LINES.
       01  LREC PIC X(10).
       FD  RPT-F REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE 3 PRESENT WHEN LINAGE-COUNTER > 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1431-linage-counter-report-source-bare
*> rules: [SR-8.4.3.14.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1431 - 8.4.3.14.3 SR1: "LINAGE-COUNTER may be referenced only in procedure division statements."
      *> The bare SOURCE LINAGE-COUNTER OF LPF is the identifier form of the same position and is refused by the
      *> same rule, under COBOL2904 and not under a COBOL0899 "does not resolve" sentence about another rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1431BAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1431bar.lst".
           SELECT RPT-F ASSIGN TO "pb1431bar.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 5 LINES.
       01  LREC PIC X(10).
       FD  RPT-F REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE 3.
           05  COLUMN 1 PIC 99 SOURCE LINAGE-COUNTER OF LPF.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1431-linage-counter-report-source-expression
*> rules: [SR-8.4.3.14.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1431 - 8.4.3.14.3 SR1: "LINAGE-COUNTER may be referenced only in procedure division statements."
      *> A report-section SOURCE clause is a data division entry, so SOURCE LINAGE-COUNTER + 1 is refused, as the
      *> data-name clause operands (OCCURS DEPENDING ON, FILE STATUS, ...) already were by COBOL2024. Before, the
      *> expression bound through the procedure-phase expression binder and read the live counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1431SRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1431src.lst".
           SELECT RPT-F ASSIGN TO "pb1431src.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 5 LINES.
       01  LREC PIC X(10).
       FD  RPT-F REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE 3.
           05  COLUMN 1 PIC 99 SOURCE LINAGE-COUNTER + 1.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1431-linage-counter-report-sum-addend
*> rules: [SR-8.4.3.14.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1431 - 8.4.3.14.3 SR1: "LINAGE-COUNTER may be referenced only in procedure division statements."
      *> A SUM addend written as LINAGE-COUNTER is the same reference in the same clause family; it used to be
      *> refused as an addend that "does not resolve to a data item" (13.18.54.3 SR5), the right outcome with the
      *> wrong rule's sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1431SUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1431sum.lst".
           SELECT RPT-F ASSIGN TO "pb1431sum.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 5 LINES.
       01  LREC PIC X(10).
       FD  RPT-F REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE 3.
           05  COLUMN 1 PIC 99 SUM LINAGE-COUNTER.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb489-linage-operand-is-linage-counter
*> rules: [SR-8.4.3.14.3-1, GR-13.18.34.4-7, FMT-13.18.34.2]
*> portable: unverified
*>---
*> ISO §2023:8.4.3.14.3 SR1 — "LINAGE-COUNTER may be referenced only in procedure division statements." A file
*> description entry is not a procedure division statement, so `FD LPG LINAGE IS LINAGE-COUNTER OF LPF LINES`
*> is not a legal reference to the register. §2023:13.18.34.4 GR7b says the same thing from the other side, and
*> the general format agrees independently: §2023:13.18.34.2 prints data-name-1, a qualified-data-name
*> (§2023:8.4.2.2.2 Format 1), while LINAGE-COUNTER is an IDENTIFIER — §2023:8.4.3.1 Format 10, qualified-linage-counter.
*> ⛔ THIS COMPILED CLEAN until kb/Work PB489 and died at OPEN with "LINAGE operand 'LPF' is not resolvable to
*> storage": the binder kept the FIRST cobolWord of the written reference, which for the register alternative
*> is the FILE-NAME QUALIFIER, so the diagnostic named a word the programmer never wrote as a data item. The
*> register and its placement rule are present in all four supported editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB489N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb489n2a.prt".
           SELECT LPG ASSIGN TO "pb489n2b.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 9 LINES.
       01 F-REC PIC X(4).
       FD LPG LINAGE IS LINAGE-COUNTER OF LPF LINES.
       01 G-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           OPEN OUTPUT LPG.
           CLOSE LPF.
           CLOSE LPG.
           STOP RUN.
