      *>--- conformance-case
      *> id: control_operands_set_the_hierarchy
      *> rules: [2014-GR-13.18.16.3-1, 2002-GR-13.16.15.3-1,
      *>    GR-13.18.16.4-1, 2014-GR-14.9.15.3-5, GR-14.9.16.4-5, 2014-GR-13.18.16.3-3, GR-13.18.16.4-3, 2002-GR-13.16.55.3-6, 2014-GR-13.18.57.3-6, GR-13.18.57.4-6, GR-14.9.16.4-3, 2002-GR-14.8.15.3-5,
      *>    2002-GR-13.16.15.3-3, 2002-GR-14.8.15.3-3,
      *>    2014-GR-14.9.15.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.16.3 GR1: "The order of appearance of the operands
      *> of the CONTROL clause establishes the levels of the control
      *> hierarchy." The first is the major control, the last the minor
      *> one. The reports R1 and R2 have the same groups and see the
      *> same data. R1 names the controls A B C, R2 names them C B A.
      *> A USE BEFORE REPORTING procedure of each group adds its name
      *> to a trace: "The declarative is invoked just before the named
      *> report group is produced" (§2014:14.9.45.3 GR8). The names H,
      *> F and D stand for heading, footing and detail.
      *> The order of the groups is that of §2014:13.18.57.3 GR6:
      *> headings from the highest level (first GENERATE) or the level
      *> of the break down to the lowest, footings from the lowest up
      *> to the level of the break, and all footings at TERMINATE.
      *>   GENERATE 1  R1 HA HB HC D          R2 HC HB HA D
      *>   2, new C    R1 FC HC D             R2 FA FB FC HC HB HA D
      *>   3, new B    R1 FC FB HB HC D       R2 FA FB HB HA D
      *>   4, new A    R1 FC FB FA HA HB HC D R2 FA HA D
      *>   TERMINATE   R1 FC FB FA            R2 FA FB FC
      *> The group entries of both reports stand in the order B C A, so
      *> a hierarchy taken from them prints other lines.
      *> Fails if the order of the operands is not the hierarchy, and
      *> if a break skips a lower level or reaches a higher one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLHIER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "CTLHIER1.TXT".
           SELECT PRT2 ASSIGN TO "CTLHIER2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "1".
       01  B PIC X VALUE "1".
       01  C PIC X VALUE "1".
       01  TR1 PIC X(24) VALUE SPACES.
       01  TR2 PIC X(24) VALUE SPACES.
       01  P1 PIC 99 VALUE 1.
       01  P2 PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE A B C.
       01  HB1 TYPE CONTROL HEADING B LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "H".
       01  HC1 TYPE CONTROL HEADING C LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "H".
       01  HA1 TYPE CONTROL HEADING A LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "H".
       01  DE1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  FB1 TYPE CONTROL FOOTING B LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       01  FC1 TYPE CONTROL FOOTING C LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       01  FA1 TYPE CONTROL FOOTING A LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R2 CONTROLS ARE C B A.
       01  HB2 TYPE CONTROL HEADING B LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "H".
       01  HC2 TYPE CONTROL HEADING C LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "H".
       01  HA2 TYPE CONTROL HEADING A LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "H".
       01  DE2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  FB2 TYPE CONTROL FOOTING B LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       01  FC2 TYPE CONTROL FOOTING C LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       01  FA2 TYPE CONTROL FOOTING A LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-HA1 SECTION.
           USE BEFORE REPORTING HA1.
       U-HA1-P.
           STRING "HA " DELIMITED BY SIZE INTO TR1
               WITH POINTER P1.
       U-HB1 SECTION.
           USE BEFORE REPORTING HB1.
       U-HB1-P.
           STRING "HB " DELIMITED BY SIZE INTO TR1
               WITH POINTER P1.
       U-HC1 SECTION.
           USE BEFORE REPORTING HC1.
       U-HC1-P.
           STRING "HC " DELIMITED BY SIZE INTO TR1
               WITH POINTER P1.
       U-FA1 SECTION.
           USE BEFORE REPORTING FA1.
       U-FA1-P.
           STRING "FA " DELIMITED BY SIZE INTO TR1
               WITH POINTER P1.
       U-FB1 SECTION.
           USE BEFORE REPORTING FB1.
       U-FB1-P.
           STRING "FB " DELIMITED BY SIZE INTO TR1
               WITH POINTER P1.
       U-FC1 SECTION.
           USE BEFORE REPORTING FC1.
       U-FC1-P.
           STRING "FC " DELIMITED BY SIZE INTO TR1
               WITH POINTER P1.
       U-DE1 SECTION.
           USE BEFORE REPORTING DE1.
       U-DE1-P.
           STRING "D " DELIMITED BY SIZE INTO TR1
               WITH POINTER P1.
       U-HA2 SECTION.
           USE BEFORE REPORTING HA2.
       U-HA2-P.
           STRING "HA " DELIMITED BY SIZE INTO TR2
               WITH POINTER P2.
       U-HB2 SECTION.
           USE BEFORE REPORTING HB2.
       U-HB2-P.
           STRING "HB " DELIMITED BY SIZE INTO TR2
               WITH POINTER P2.
       U-HC2 SECTION.
           USE BEFORE REPORTING HC2.
       U-HC2-P.
           STRING "HC " DELIMITED BY SIZE INTO TR2
               WITH POINTER P2.
       U-FA2 SECTION.
           USE BEFORE REPORTING FA2.
       U-FA2-P.
           STRING "FA " DELIMITED BY SIZE INTO TR2
               WITH POINTER P2.
       U-FB2 SECTION.
           USE BEFORE REPORTING FB2.
       U-FB2-P.
           STRING "FB " DELIMITED BY SIZE INTO TR2
               WITH POINTER P2.
       U-FC2 SECTION.
           USE BEFORE REPORTING FC2.
       U-FC2-P.
           STRING "FC " DELIMITED BY SIZE INTO TR2
               WITH POINTER P2.
       U-DE2 SECTION.
           USE BEFORE REPORTING DE2.
       U-DE2-P.
           STRING "D " DELIMITED BY SIZE INTO TR2
               WITH POINTER P2.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT1 PRT2
           INITIATE R1 R2
           PERFORM GEN-BOTH
           MOVE "2" TO C
           PERFORM GEN-BOTH
           MOVE "2" TO B
           PERFORM GEN-BOTH
           MOVE "2" TO A
           PERFORM GEN-BOTH
           TERMINATE R1 R2
           PERFORM SHOW-BOTH
           CLOSE PRT1 PRT2
           STOP RUN.
       GEN-BOTH.
           GENERATE DE1
           GENERATE DE2
           PERFORM SHOW-BOTH.
       SHOW-BOTH.
           DISPLAY "R1 " TR1
           DISPLAY "R2 " TR2
           MOVE SPACES TO TR1 TR2
           MOVE 1 TO P1 P2.
