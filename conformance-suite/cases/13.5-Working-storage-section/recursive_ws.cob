*>--- conformance-case
*> id: recursive_ws
*> rules: [GR-13.5.4-1, GR-14.9.5.4-1, GR-14.9.5.4-3, GR-14.9.5.4-6,
*>    FMT-11.10.2, FMT-14.9.5.2, 2014-GR-13.5.3-1, 2014-GR-13.6.3-1,
*>    2014-GR-14.9.5.3-3, 2014-GR-14.9.5.3-6, 2014-GR-8.6.3-p7,
*>    2014-GR-8.6.5-p4, 2014-GR-8.6.5-p5, 2002-GR-13.4.3-1,
*>    2002-FMT-11.9.1, 2014-FMT-11.10.1, 2002-GR-8.6.5-p5, GR-8.6.6-p5, GR-13.6.4-1,
*>    GR-8.6.4-p6, 2002-GR-8.6.3-p7, GR-8.6.4-p7, 2002-GR-8.6.3-p10,
*>    2014-GR-8.6.3-p10, GR-8.6.4-p10, GR-14.9.4.4-3, 2002-GR-13.5.3-1,
*>    2002-GR-8.6.3-p4, 2014-GR-8.6.3-p4, GR-8.6.4-p4,
*>    2002-GR-8.6.5-p4, GR-8.6.6-p4]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> ISO 8.6.6 (:8819 a recursive program's internal data is initialized per 14.6.2; :8821
      *> functions are ALWAYS recursive) + 13.5.4 GR1 (the WS of a non-initial program or a function
      *> is STATIC data) + 14.6.2.3.3 (static data is in LAST-USED state: ONE copy shared across all
      *> concurrent and successive activations) + 13.6.4 GR1 / 14.6.2.3.2 (LOCAL-STORAGE is AUTOMATIC
      *> data: a fresh copy in INITIAL state on EVERY activation) + 14.9.5 GR3 (after CANCEL the next
      *> activation finds the initial state - including the static WS).
      *> Depth-3 self-recursion: WS-CTR accumulates ACROSS activations (D1 shows WS=03; the outer
      *> depths still see 03 after return - one shared copy), while LS-V re-initializes AT EACH DEPTH
      *> (D3/D2/D1 show 5+depth, never an accumulated value) and each activation KEEPS ITS OWN LS copy
      *> across the nested call (R-lines). CANCEL then re-calls: WS back to initial (D1 WS=01).
      *> The UDF twin: FCTR-P10RW's WS call-counter accumulates across three invocations (1, 2, 13).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FCTR-P10RW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9(4) VALUE 0.
       LINKAGE SECTION.
       01 L-A PIC 9(2).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
       P.
           ADD 1 TO WS-CNT.
           COMPUTE L-R = WS-CNT + L-A.
           GOBACK.
       END FUNCTION FCTR-P10RW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWMAIN-P10RW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FCTR-P10RW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9(1).
       01 WS-F PIC 9(4).
       01  WS-F-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 3 TO WS-D.
           CALL "RWREC-P10RW" USING WS-D.
           CANCEL "RWREC-P10RW".
           MOVE 1 TO WS-D.
           CALL "RWREC-P10RW" USING WS-D.
           COMPUTE WS-F = FUNCTION FCTR-P10RW(0).
           MOVE WS-F TO WS-F-E
           DISPLAY "U1=" WS-F-E.
           COMPUTE WS-F = FUNCTION FCTR-P10RW(0).
           MOVE WS-F TO WS-F-E
           DISPLAY "U2=" WS-F-E.
           COMPUTE WS-F = FUNCTION FCTR-P10RW(10).
           MOVE WS-F TO WS-F-E
           DISPLAY "U3=" WS-F-E.
           STOP RUN.
       END PROGRAM RWMAIN-P10RW.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWREC-P10RW RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CTR PIC 9(2) VALUE 0.
       01  L-D-E PIC X.
       01  WS-CTR-E PIC Z9.
       01  LS-V-E PIC Z9.
       LOCAL-STORAGE SECTION.
       01 LS-V PIC 9(2) VALUE 5.
       01 LS-N PIC 9(1).
       LINKAGE SECTION.
       01 L-D PIC 9(1).
       PROCEDURE DIVISION USING L-D.
       P.
           ADD 1 TO WS-CTR.
           ADD L-D TO LS-V.
           MOVE L-D TO L-D-E
           MOVE WS-CTR TO WS-CTR-E
           MOVE LS-V TO LS-V-E
           DISPLAY "D" L-D-E " WS=" WS-CTR-E " LS=" LS-V-E.
           IF L-D > 1
               COMPUTE LS-N = L-D - 1
               CALL "RWREC-P10RW" USING LS-N
           END-IF.
           MOVE L-D TO L-D-E
           MOVE WS-CTR TO WS-CTR-E
           MOVE LS-V TO LS-V-E
           DISPLAY "R" L-D-E " WS=" WS-CTR-E " LS=" LS-V-E.
           GOBACK.
       END PROGRAM RWREC-P10RW.

