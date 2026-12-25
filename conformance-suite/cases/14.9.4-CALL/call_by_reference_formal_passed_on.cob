*>--- conformance-case
*> id: call_by_reference_formal_passed_on
*> rules: [GR-14.2.3-8, GR-14.9.4.4-3, GR-14.6.1-p3,
*>    GR-14.6.13.1.6-T13.95, GR-8.6.4-p10,
*>    2014-GR-14.6.12.1.5-T14.70, 2002-GR-14.5.12.1.5-T14.59,
*>    2002-GR-14.1.3-5, 2014-GR-14.2.3-5, GR-14.2.3-5,
*>    2002-GR-14.1.3-8, 2014-GR-14.2.3-8, 2002-GR-8.6.3-p10,
*>    2014-GR-8.6.3-p10, 2014-GR-14.6.12.1.5-T14.71,
*>    2002-GR-14.5.12.1.5-T14.60, 2014-GR-14.6.12.1.5-T14.75,
*>    2002-GR-14.5.12.1.5-T14.64, GR-14.6.13.1.6-T13.102,
*>    2014-GR-14.6.12.1.5-T14.77, 2002-GR-14.5.12.1.5-T14.66]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> kb/Work PB4768 - a formal passed on BY REFERENCE through a deep recursion is the SAME storage at every level.
      *> Derived from ISO/IEC 1989:2023:
      *>   cite.py --check 14.2.3 "the activated runtime element operates as if the formal parameter occupies the
      *>     same storage area as the argument" -> OK 8): at every level L-A is the driver's X, however many levels
      *>     passed it on, so a store through it at the deepest level reaches X.
      *>   cite.py --check 14.9.4.4 "the EC-PROGRAM-RESOURCES exception condition is set to exist, the program
      *>     call is not successful, and execution continues" -> OK 3) c): the CALL at the deepest level fails, its
      *>     declarative runs, RESUME AT NEXT STATEMENT returns control, and the run CONTINUES - it neither ends
      *>     nor crashes.
      *> Each chain recurses (through the formal, never a copy of it) until a level's CALL cannot activate (the one
      *> resource checked is the stack an activation needs, docs/CONFORMANCE.md DOC-A.1-14), so the depth is the
      *> implementor's and no line below prints it. DERIVATION of every .out line, once per chain (DPX: PIC X(4),
      *> DPN: PIC 9(4), DPC: PIC 9(4) COMP):
      *>   DECL EC-PROGRAM-RESOURCES   the failing level's declarative (EXCEPTION-STATUS names the condition).
      *>   AT-FAIL L-A=<v>             control returned to the failing level after its CALL: L-A still holds the
      *>                               driver's value (ABCD / 1234), read through every level that passed it on.
      *>   BACK X=<w>                  the failing level stored the new value into L-A; every level returned, and the
      *>                               driver's own item holds it (GR8: the same storage area).
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRP-DRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X(4) VALUE "ABCD".
       01 XN PIC 9(4) VALUE 1234.
       01 XC PIC 9(4) COMP VALUE 1234.
       01  XN-E PIC ZZZ9.
       01  XC-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P.
           CALL "CBRP-DPX" USING XA
           DISPLAY "BACK X=" XA
           CALL "CBRP-DPN" USING XN
           MOVE XN TO XN-E
           DISPLAY "BACK X=" XN-E
           CALL "CBRP-DPC" USING XC
           MOVE XC TO XC-E
           DISPLAY "BACK X=" XC-E
           STOP RUN.
       END PROGRAM CBRP-DRV.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRP-DPX RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9(9) VALUE 0.
       01 FAIL-DEPTH PIC 9(9) VALUE 0.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH PIC 9(9).
       LINKAGE SECTION.
       01 L-A PIC X(4).
       PROCEDURE DIVISION USING L-A.
       DECLARATIVES.
       H-DP SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       H-DP-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS
           MOVE DEPTH TO FAIL-DEPTH
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           ADD 1 TO DEPTH
           MOVE DEPTH TO MY-DEPTH
           CALL "CBRP-DPX" USING L-A
           IF MY-DEPTH = FAIL-DEPTH
               DISPLAY "AT-FAIL L-A=" L-A
               MOVE "WXYZ" TO L-A
           END-IF
           SUBTRACT 1 FROM DEPTH
           GOBACK.
       END PROGRAM CBRP-DPX.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRP-DPN RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9(9) VALUE 0.
       01 FAIL-DEPTH PIC 9(9) VALUE 0.
       01  L-A-E PIC ZZZ9.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH PIC 9(9).
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       DECLARATIVES.
       H-DP SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       H-DP-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS
           MOVE DEPTH TO FAIL-DEPTH
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           ADD 1 TO DEPTH
           MOVE DEPTH TO MY-DEPTH
           CALL "CBRP-DPN" USING L-A
           IF MY-DEPTH = FAIL-DEPTH
               MOVE L-A TO L-A-E
               DISPLAY "AT-FAIL L-A=" L-A-E
               MOVE 4321 TO L-A
           END-IF
           SUBTRACT 1 FROM DEPTH
           GOBACK.
       END PROGRAM CBRP-DPN.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRP-DPC RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9(9) VALUE 0.
       01 FAIL-DEPTH PIC 9(9) VALUE 0.
       01  L-A-E PIC ZZZ9.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH PIC 9(9).
       LINKAGE SECTION.
       01 L-A PIC 9(4) COMP.
       PROCEDURE DIVISION USING L-A.
       DECLARATIVES.
       H-DP SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       H-DP-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS
           MOVE DEPTH TO FAIL-DEPTH
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           ADD 1 TO DEPTH
           MOVE DEPTH TO MY-DEPTH
           CALL "CBRP-DPC" USING L-A
           IF MY-DEPTH = FAIL-DEPTH
               MOVE L-A TO L-A-E
               DISPLAY "AT-FAIL L-A=" L-A-E
               MOVE 4321 TO L-A
           END-IF
           SUBTRACT 1 FROM DEPTH
           GOBACK.
       END PROGRAM CBRP-DPC.
