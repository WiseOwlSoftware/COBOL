*>--- conformance-case
*> id: pb4827_median_of_a_dynamic_capacity_table_all
*> rules: [RV-15.61.4-2, RV-15.61.4-1, 2014-AR-15.3-p7, AR-15.3-p7,
*>    2014-RV-15.57.3-1, 2014-RV-15.57.3-2]
*> accept: {from: 2014}
*> requires: [A.3-22, A.4.4]
*> source-format: free
*>---
      *> A subscript ALL over an OCCURS DYNAMIC table stands for as many arguments as the table's current capacity
      *> (§2023:15.3, §2014:15.3), so whether the number of arguments of MEDIAN is odd (§2023:15.61.4 RV1) or even
      *> (RV2, "the arithmetic mean of the two middle values") is a fact of the run. The values are exact in every
      *> floating-point format.
      *>   M3  capacity 4: 0.125 0.5 0.75 0.875 and 0.25, five values; the middle one is 0.5.
      *>   M1  capacity 3: 0.125 0.5 0.75 and 0.25, four values; (0.25 + 0.5) / 2 = 0.375.
      *>   M2  capacity 2: 0.125 0.5 and 0.25, three values; the middle one is 0.25.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4827DYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TC.
          05 U USAGE FLOAT-LONG OCCURS DYNAMIC CAPACITY IN CAP FROM 1 TO 4.
       01 Q PIC 9V99 VALUE 0.25.
       01 E PIC 9.999.
       PROCEDURE DIVISION.
           SET CAP TO 4
           MOVE 0.125 TO U (1)
           MOVE 0.5 TO U (2)
           MOVE 0.75 TO U (3)
           MOVE 0.875 TO U (4)
           COMPUTE E ROUNDED = FUNCTION MEDIAN (U (ALL) Q)
           DISPLAY "M3 " E
           SET CAP TO 3
           COMPUTE E ROUNDED = FUNCTION MEDIAN (U (ALL) Q)
           DISPLAY "M1 " E
           SET CAP TO 2
           COMPUTE E ROUNDED = FUNCTION MEDIAN (U (ALL) Q)
           DISPLAY "M2 " E
           STOP RUN.
       END PROGRAM PB4827DYP.
