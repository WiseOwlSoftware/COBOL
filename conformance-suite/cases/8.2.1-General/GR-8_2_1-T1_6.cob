      *>--- conformance-case
      *> id: GR-8_2_1-T1_6
      *> rules: [GR-8.2.1-T1.6, GR-8.2.1-p3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.2.1 table: LC_TIME governs both locale date and time
      *> functions. Each is compared with the same function with the
      *> locale-name as its argument; the texts are the locales' and
      *> are not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR8DRAFT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 DCUR PIC X(40).
       01 T1 PIC X(40).
       01 T2 PIC X(40).
       01 TCUR PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE("20021231" L2) TO D2
           MOVE FUNCTION LOCALE-TIME("134507" L1) TO T1
           MOVE FUNCTION LOCALE-TIME("134507" L2) TO T2
           IF D1 NOT = D2 AND T1 NOT = T2
               DISPLAY "THE LOCALES DIFFER"
           ELSE
               DISPLAY "THE LOCALES AGREE"
           END-IF
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE("20021231") TO DCUR
           MOVE FUNCTION LOCALE-TIME("134507") TO TCUR
           IF DCUR = D2 DISPLAY "DATE CURRENT=L2"
           ELSE DISPLAY "DATE CURRENT BAD" END-IF
           IF TCUR = T2 DISPLAY "TIME CURRENT=L2"
           ELSE DISPLAY "TIME CURRENT BAD" END-IF
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO DCUR
           IF DCUR = D1 DISPLAY "DATE ARG WINS"
           ELSE DISPLAY "DATE ARG BAD" END-IF
           SET LOCALE LC_COLLATE LC_MONETARY TO L1
           MOVE FUNCTION LOCALE-DATE("20021231") TO DCUR
           IF DCUR = D2 DISPLAY "DATE LC_TIME ONLY"
           ELSE DISPLAY "DATE OTHER CATS LEAK" END-IF
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-TIME("134507") TO TCUR
           IF TCUR = T1 DISPLAY "TIME CURRENT=L1"
           ELSE DISPLAY "TIME CURRENT BAD" END-IF
           STOP RUN.
