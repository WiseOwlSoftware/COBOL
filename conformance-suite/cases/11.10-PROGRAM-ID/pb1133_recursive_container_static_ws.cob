*>--- conformance-case
*> id: pb1133_recursive_container_static_ws
*> rules: [GR-11.10.4-5, GR-13.5.4-1, GR-14.6.2.3.2-3,
*>    GR-14.6.2.3.2-L2.2, 2014-GR-14.6.2.1.2.1-1,
*>    2014-GR-14.6.2.1.2.1-L2.1, 2014-GR-14.6.2.1.2.1-3,
*>    2014-GR-14.9.5.3-4, 2014-FMT-13.18.27.1, 2014-FMT-10.6.1,
*>    GR-8.6.4-p6, FMT-10.6.1, 2002-FMT-13.16.25.1, 2002-GR-13.4.3-1,
*>    2014-GR-13.5.3-1, 2002-GR-14.5.2.1.2.1-1, GR-14.6.2.3.2-1,
*>    2002-GR-14.5.2.1.2.1-3, 2002-GR-14.8.5.3-4, GR-14.9.5.4-4,
*>    GR-14.6.2.3.2-2, 2014-GR-14.6.2.1.2.1-2]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB1133 - A RECURSIVE PROGRAM THAT CONTAINS PROGRAMS OWNS STATIC WORKING-STORAGE, AND ITS CONTAINEES
      *>   REACH ITS GLOBAL DATA THROUGH THAT STATIC COPY.
      *>   13.5.4 GR1: the working-storage of a program that does not have the initial attribute is STATIC data (one
      *>     copy in the run unit); 14.6.2.3.3: static data is in the LAST-USED state when the program is activated
      *>     again; 14.6.2.3.2 case 3: it is placed in the INITIAL state "after the execution of a CANCEL statement
      *>     referencing the program"; 11.10.4 GR4: the RECURSIVE clause makes the program AND ANY PROGRAMS CONTAINED
      *>     WITHIN IT recursive, so INNER's working-storage is static too; 13.18.27.4 GR2: a contained program may
      *>     reference a global name of its container without describing it again.
      *>   Derived trace (every row computed from those rules, not from a run):
      *>     call 1: CTR 1, GCTR 11, GTAB(2) is 0, GBASE is AB; INNER: ICTR 1, GCTR 16, GTAB(2) 7, GBASE XY.
      *>     call 2 (last-used): CTR 2, GCTR 17, GTAB(2) still 7, GBASE still XY; INNER: ICTR 2, GCTR 22.
      *>     CANCEL "CONT1133" (case 3, and by 14.9.5 GR4 over the program it contains): everything back to initial.
      *>     call 3: CTR 1, GCTR 11, GTAB(2) 0 and GBASE AB again, INNER's ICTR 1 again.
      *>   Each leg can fail: the program is refused outright, or INNER's GCTR / GTAB / GBASE write lands in a private
      *>   copy (C pre-INNER shows the container's own value), or CANCEL leaves a static member behind.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1133OK.
       PROCEDURE DIVISION.
           CALL "CONT1133"
           CALL "CONT1133"
           CANCEL "CONT1133"
           CALL "CONT1133"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONT1133 RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTR PIC 99 VALUE 0.
       01 GCTR PIC 99 VALUE 10 GLOBAL.
       01 GTAB GLOBAL.
          05 TE PIC 9 OCCURS 3 INDEXED BY TI VALUE 0.
       01 GBASE PIC XX VALUE "AB" GLOBAL.
       01 GB REDEFINES GBASE PIC XX.
       01  CTR-E PIC Z9.
       01  GCTR-E PIC Z9.
       01  TE-E1 PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CTR
           ADD 1 TO GCTR
           MOVE CTR TO CTR-E
           MOVE GCTR TO GCTR-E
           MOVE TE (2) TO TE-E1
           DISPLAY "C CTR=" CTR-E " G=" GCTR-E " PRE=" TE-E1 " " GB
           CALL "INNER1133"
           MOVE GCTR TO GCTR-E
           MOVE TE (2) TO TE-E1
           DISPLAY "C POST G=" GCTR-E " TE=" TE-E1 " " GB
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1133.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ICTR PIC 99 VALUE 0.
       01  ICTR-E PIC Z9.
       01  GCTR-E PIC Z9.
       PROCEDURE DIVISION.
           ADD 1 TO ICTR
           ADD 5 TO GCTR
           SET TI TO 2
           MOVE 7 TO TE (TI)
           MOVE "XY" TO GBASE
           MOVE ICTR TO ICTR-E
           MOVE GCTR TO GCTR-E
           DISPLAY "I ICTR=" ICTR-E " G=" GCTR-E
           GOBACK.
       END PROGRAM INNER1133.
       END PROGRAM CONT1133.
       END PROGRAM PB1133OK.
