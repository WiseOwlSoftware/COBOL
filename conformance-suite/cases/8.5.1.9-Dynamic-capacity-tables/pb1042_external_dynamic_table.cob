*>--- conformance-case
*> id: pb1042_external_dynamic_table
*> rules: [SR-8.5.1.9.1-3, 2014-GR-8.5.1.6.3.2-p1, 2014-AR-15.3-p3]
*> accept: [2014]
*> requires: [A.4.4]
*> source-format: free
*>---
      *> kb/Work PB1042 — a dynamic-capacity table in an EXTERNAL record, shared by two programs.
      *> ISO/IEC 1989:2023 §2023:8.5.1.9.1 SR3: a dynamic-capacity table "may be defined in any place,
      *> other than the file section, in which a fixed-capacity table may be defined", and an
      *> EXTERNAL record of the working-storage section is such a place. §2023:13.18.22.4 GR1: every
      *> program describing PB1042XR references the ONE run-unit record, so the occurrences one
      *> program creates (§2023:8.5.1.9.3, a receiving subscript past the current capacity) exist in
      *> the other. A group MOVE recreates the receiving table (§2023:14.6.9.2); INITIALIZE leaves the
      *> capacity unchanged (§2023:14.9.20.4 GR10); SEARCH bounds at the current capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042XA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB1042XR EXTERNAL.
          05 XH PIC X(3).
          05 T OCCURS DYNAMIC CAPACITY IN XC FROM 1 TO 5
               INDEXED BY TX.
             10 TA PIC X(2).
             10 TN PIC 9(3).
          05 XZ PIC X(2).
       01 YR.
          05 YH PIC X(3).
          05 Y OCCURS DYNAMIC CAPACITY IN YC FROM 1 TO 5.
             10 YA PIC X(2).
             10 YN PIC 9(3).
          05 YZ PIC X(2).
       01 N PIC 9(4).
       01  XC-E PIC Z9.
       01  N-E PIC ZZZ9.
       01  TN-E1 PIC ZZ9.
       01  TN-E2 PIC ZZ9.
       01  YC-E PIC Z9.
       01  FN-SUM-E1 PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "HHH" TO XH
           MOVE "ZZ" TO XZ
           MOVE "AA" TO TA(1)
           MOVE 11 TO TN(1)
           MOVE "BB" TO TA(2)
           MOVE 22 TO TN(2)
           MOVE XC TO XC-E
           DISPLAY "A1 " XC-E " [" PB1042XR "]"
           CALL "PB1042XB"
           MOVE XC TO XC-E
           DISPLAY "A2 " XC-E " [" PB1042XR "]"
           MOVE PB1042XR TO YR
           MOVE YC TO YC-E
           DISPLAY "A3 " YC-E " [" YR "]"
           MOVE FUNCTION LENGTH(PB1042XR) TO N
           MOVE N TO N-E
           MOVE FUNCTION SUM (TN(ALL)) TO FN-SUM-E1
           DISPLAY "A4 " N-E " " FN-SUM-E1
           SET TX TO 1
           SEARCH T
              AT END DISPLAY "A5 NOT FOUND"
              WHEN TA(TX) = "DD"
              MOVE TN (TX) TO TN-E1
              DISPLAY "A5 FOUND " TN-E1
           END-SEARCH
           SET XC TO 1
           MOVE XC TO XC-E
           DISPLAY "A6 " XC-E " [" PB1042XR "]"
           MOVE "QQQ" TO YH
           SET YC TO 3
           MOVE "KK" TO YA(3)
           MOVE 777 TO YN(3)
           MOVE YR TO PB1042XR
           MOVE XC TO XC-E
           MOVE TN (3) TO TN-E2
           DISPLAY "A7 " XC-E " [" PB1042XR "] " TA(2) TN-E2
           INITIALIZE PB1042XR
           MOVE XC TO XC-E
           DISPLAY "A8 " XC-E " [" PB1042XR "]"
           STOP RUN.
       END PROGRAM PB1042XA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042XB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB1042XR EXTERNAL.
          05 XH PIC X(3).
          05 T OCCURS DYNAMIC CAPACITY IN XC FROM 1 TO 5.
             10 TA PIC X(2).
             10 TN PIC 9(3).
          05 XZ PIC X(2).
       01  XC-E PIC Z9.
       01  TN-E1 PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE XC TO XC-E
           MOVE TN (2) TO TN-E1
           DISPLAY "B1 " XC-E " " TA(2) " " TN-E1
           MOVE SPACES TO TA(3)
           MOVE 0 TO TN(3)
           MOVE "DD" TO TA(4)
           MOVE 44 TO TN(4)
           GOBACK.
       END PROGRAM PB1042XB.
