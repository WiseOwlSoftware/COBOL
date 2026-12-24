*>--- conformance-case
*> id: pb4764_length_of_variable_length_group_length
*> rules: [AR-15.50.3-1, AR-15.14.3-1]
*> accept: [2002]
*> source-format: free
*>---
      *> PB4764 - the length of a function-identifier whose value is a variable-length group's LENGTH. ISO §2023:15.50.3 AR1 and §2023:15.14.3 AR1
      *> admit "a data item of any class or category", and a function-identifier "references a temporary data item" (§2023:8.4.3.2.4 GR1),
      *> so FUNCTION LENGTH (FUNCTION LENGTH (VG)) is legal, and the same bare function inside BYTE-LENGTH. The temporary's
      *> characteristics are the implementor's (§2023:15.4.1, DOC-A.1-92), so each leg shows only that the length is a
      *> positive number. The inner LENGTH (VG) is the current length (§2023:15.50.4 RV4b), 3.
      *> Each leg was refused COBOL1627 as "an arithmetic expression" because the argument's BoundBinary sum had no arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4764ACCEPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K     PIC 9 VALUE 3.
       01 VG.
          05 T  PIC X OCCURS 1 TO 9 DEPENDING ON K.
       01 N     PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH(VG)
           MOVE N TO N-E
           DISPLAY "L-VG " N-E
           COMPUTE N = FUNCTION LENGTH(FUNCTION LENGTH(VG))
           IF N > 0 DISPLAY "L-L-VG POSITIVE" ELSE DISPLAY "L-L-VG ZERO" END-IF
           COMPUTE N = FUNCTION LENGTH(FUNCTION BYTE-LENGTH(VG))
           IF N > 0 DISPLAY "L-B-VG POSITIVE" ELSE DISPLAY "L-B-VG ZERO" END-IF
           COMPUTE N = FUNCTION BYTE-LENGTH(FUNCTION LENGTH(VG))
           IF N > 0 DISPLAY "B-L-VG POSITIVE" ELSE DISPLAY "B-L-VG ZERO" END-IF
           COMPUTE N = FUNCTION BYTE-LENGTH(FUNCTION BYTE-LENGTH(VG))
           IF N > 0 DISPLAY "B-B-VG POSITIVE" ELSE DISPLAY "B-B-VG ZERO" END-IF
           STOP RUN.
