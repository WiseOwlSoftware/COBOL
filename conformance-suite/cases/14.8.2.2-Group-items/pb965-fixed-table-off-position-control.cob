*>--- conformance-case
*> id: pb965-fixed-table-off-position-control
*> rules: [SR-14.8.2.2-p3, GR-8.5.1.12.1-1, 2014-GR-8.5.1.9-1,
*>    2014-SR-14.8.1.1-p3]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:8.5.1.12.1 GR1: the table RT stands at relative byte position 2 like the dynamic-capacity
*> table L1, so the two correspond and SH is compatible with LG. The control of
*> pb965-fixed-table-off-position, whose CALL passes SG with its table at position 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SG.
          05 S1 PIC X(3) VALUE "CDE".
          05 ST PIC X OCCURS 3 VALUE "T".
          05 S3 PIC X(2) VALUE "EF".
       01 SH.
          05 R1 PIC X(2) VALUE "CD".
          05 RT PIC X OCCURS 3 VALUE "T".
          05 R3 PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
           CALL "PB965NS" AS NESTED USING SH
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB965NS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 L0 PIC X(2).
          05 L1 PIC X OCCURS DYNAMIC CAPACITY IN LCAP.
          05 L3 PIC X(2).
       PROCEDURE DIVISION USING LG.
           DISPLAY "CALLED".
           GOBACK.
       END PROGRAM PB965NS.
       END PROGRAM PB965NEG.
