*>--- conformance-case
*> id: pb204-nested-vlg-position-control
*> rules: [GR-8.5.1.12.1-3, GR-8.5.1.12.2-p1, 2014-GR-8.5.1.9.1-p1, 2014-GR-8.5.1.9-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.5.1.12.2 p1: WD and LD both start at relative byte position 4, so they correspond and VH
*> is compatible with LVG. The control of pb204-nested-vlg-position, whose CALL passes VG with its
*> dynamic-length item at position 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 VF PIC X(3).
          05 VD PIC X DYNAMIC LENGTH.
          05 VT PIC X(2).
       01 VH.
          05 WF PIC X(4).
          05 WD PIC X DYNAMIC LENGTH.
          05 WT PIC X.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB204N1S" AS NESTED USING VH
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N1S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LVG.
          05 LF PIC X(4).
          05 LD PIC X DYNAMIC LENGTH.
          05 LT PIC X.
       PROCEDURE DIVISION USING LVG.
       S1.
           DISPLAY "CALLED".
       END PROGRAM PB204N1S.
       END PROGRAM PB204N1.
