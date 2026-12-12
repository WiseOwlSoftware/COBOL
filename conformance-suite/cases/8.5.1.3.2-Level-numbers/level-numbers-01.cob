      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb485_level_number_legal_forms
      *> rules: [GR-8.5.1.3.2-1, SR-13.18.33.3-3, SR-13.18.33.3-5, 1985-GR-IV.4.3.2.1-1, 1985-SR-VI.5.7.3-3, 1985-GR-VI.5.7.4-1]
      *> accept: [85]
      *>---
      *> ISO 13.18.33.3 SR3/SR5 and 13.18.33.4 GR2 -- the OVER-REJECTION
      *> GUARD for the COBOL1746 screen. Every level-number the
      *> standard permits in the working-storage section is written here
      *> and must still compile at COBOL-85, the earliest edition the
      *> matrix covers: the 01 through 09 spellings SR3 sanctions ("A
      *> level-number in the range of 1 through 9 may be specified as 01
      *> through 09"), the bare 1 spelling of the same value, the top of
      *> the 13.18.33.1 hierarchy range at 49, and the three special
      *> levels 13.18.33.4 GR2 assigns -- 66 RENAMES, 77 noncontiguous,
      *> 88 condition-name. A screen that tested a flat range, or that
      *> compared the level TEXT instead of its VALUE, would reject one
      *> of these. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  L2.
               03  L3.
                   04  L4.
                       05  L5.
                           06  L6.
                               07  L7.
                                   08  L8.
                                       09  L9 PIC X(2) VALUE "AB".
       01  H.
           10  H10.
               49  H49 PIC X(3) VALUE "XYZ".
           10  H2 PIC X(2) VALUE "PQ".
       66  R-ALL RENAMES H10 THRU H2.
       77  IND PIC 9 VALUE 1.
       88  IND-ON VALUE 1.
       1   ONEV PIC X VALUE "Z".
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY L9
           DISPLAY H49
           DISPLAY R-ALL
           IF IND-ON DISPLAY "ON" END-IF
           DISPLAY ONEV
           EXIT PROGRAM.
       END PROGRAM PB485P1.
      *>--- test
      *> id: pb1954_report_level_hierarchy_legal
      *> rules: [GR-8.5.1.3.2-2]
      *> accept: [85]
      *>---
      *> kb/Work PB1954 - COMPILE-ONLY positive. ISO 8.5.1.3.2 (cite.py OK) asks numerically equal level-numbers of
      *> the items immediately subordinate to ONE group item, so each group chooses its own: D1's members are 03 and
      *> D2's are 07; in D1 the first LINE's columns are 07 and the second LINE's are 05, a different group each; and
      *> a level that returns to an earlier sibling's number after deeper nesting (the second 03 LINE) is that
      *> sibling's equal. ISO 13.18.33.1 (cite.py OK) gives report group entries the data hierarchy. Every entry here
      *> obeys the rule, so the compile must stay clean at every edition; the negatives
      *> pb1954-report-unequal-sibling-levels and pb1954-report-unequal-line-levels pin the refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB1954RPTOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "w37bpb1954ok.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               07  COLUMN 1 PIC X VALUE "A".
               07  COLUMN 3 PIC X VALUE "B".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "C".
       01  D2 TYPE DE.
           07  LINE PLUS 1.
               09  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R1.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM W37BPB1954RPTOK.
