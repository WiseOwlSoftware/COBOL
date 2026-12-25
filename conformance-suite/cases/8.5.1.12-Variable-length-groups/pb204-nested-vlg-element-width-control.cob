*>--- conformance-case
*> id: pb204-nested-vlg-element-width-control
*> rules: [GR-8.5.1.12.1-2, 2014-GR-8.5.1.9-2, GR-8.5.1.12.3-p2, 2014-GR-8.5.1.9.2-p2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.5.1.12.3 p2: the elements of WT and LT are fixed-length groups of four bytes, so the
*> tables match and VH is compatible with LVG. The control of pb204-nested-vlg-element-width, whose
*> CALL passes VG with elements of three bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 VF PIC X(2).
          05 VT OCCURS DYNAMIC CAPACITY IN VC FROM 1.
             10 VT-N PIC 9(2).
             10 VT-A PIC X.
       01 VH.
          05 WF PIC X(2).
          05 WT OCCURS DYNAMIC CAPACITY IN WC FROM 1.
             10 WT-A PIC X(2).
             10 WT-N PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB204N2S" AS NESTED USING VH
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB204N2S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LVG.
          05 LF PIC X(2).
          05 LT OCCURS DYNAMIC CAPACITY IN LC FROM 1.
             10 LT-N PIC 9(2).
             10 LT-A PIC X(2).
       PROCEDURE DIVISION USING LVG.
       S1.
           DISPLAY "CALLED".
       END PROGRAM PB204N2S.
       END PROGRAM PB204N2.
