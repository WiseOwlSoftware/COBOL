*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1269_dyn_overflow_resume_next
*> rules: [GR-8.5.1.9.6-1, GR-13.18.38.4-14, GR-13.18.38.4-17]
*> accept: [2014]
*> portable: unverified
*>---
      >>TURN EC-BOUND-OVERFLOW CHECKING ON
      *> kb/Work PB1269 - EC-BOUND-OVERFLOW on the implicit growth of a dynamic-capacity table, handled by a
      *> declarative that executes RESUME AT NEXT STATEMENT: ISO 8.5.1.9.6 1) - "If checking for the
      *> EC-BOUND-OVERFLOW exception condition ... results in the execution of a declarative procedure ...
      *> that executes a RESUME statement with the NEXT STATEMENT phrase, the operation shall be allowed to
      *> continue, thus exceeding the receiving table's specified expected capacity." So MOVE 22 TO WS-E (6)
      *> takes the FROM 2 TO 4 table to capacity 6 with E6 = 022, and the second growth (to 7) raises
      *> nothing because the expected capacity was already exceeded before it ("If the change in capacity
      *> was implicit and the expected capacity had already been exceeded before the operation, no exception
      *> shall exist") - one declarative call in all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1269-DYN-OVERFLOW-RESUME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP
                FROM 2 TO 4.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
       D1-P.
           ADD 1 TO N.
           DISPLAY "DECL=[" FUNCTION EXCEPTION-STATUS "]".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 22 TO WS-E (6).
           DISPLAY "CAP=" WS-CAP.
           DISPLAY "E6=" WS-E (6).
           MOVE 33 TO WS-E (7).
           DISPLAY "CAP=" WS-CAP " N=" N " E7=" WS-E (7).
           GOBACK.
END PROGRAM PB1269-DYN-OVERFLOW-RESUME.
*>--- test
*> id: ec_bound_overflow
*> rules: [GR-8.5.1.9.6-1, GR-13.18.38.4-17]
*> accept: [2014]
*> portable: unverified
*>---
      *> EC-BOUND-OVERFLOW (ISO §2023:8.5.1.9.6 GR1; Table 13 Nonfatal): a dynamic-capacity
      *> table (OCCURS DYNAMIC, §2023:8.5.1.9 — COBOL-2014) whose IMPLICIT growth (a receiving
      *> subscript) first crosses its expected capacity (TO integer-5) sets the nonfatal
      *> EC-BOUND-OVERFLOW under CHECKING ON. GR1's "if the change in capacity was implicit
      *> and the expected capacity had already been exceeded before the operation, no
      *> exception shall exist" makes it the FIRST crossing only. Observed via
      *> FUNCTION EXCEPTION-STATUS (§2023:15.33); SET LAST EXCEPTION TO OFF clears it (§2023:14.9.39
      *> Format 13). The growth proceeds regardless (nonfatal), so with checking OFF the
      *> observable result is identical.
      >>TURN EC-BOUND-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-BOUND-OVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> grow 2 -> 3: 3 not past expected 4 -> no EC.
           MOVE 11 TO WS-E (3).
           DISPLAY "S1=" FUNCTION EXCEPTION-STATUS.
      *> grow 3 -> 5: first crossing of expected 4 -> EC-BOUND-OVERFLOW (nonfatal).
           MOVE 22 TO WS-E (5).
           DISPLAY "S2=" FUNCTION EXCEPTION-STATUS.
           SET LAST EXCEPTION TO OFF.
      *> grow 5 -> 7: already exceeded before an implicit change -> GR1 no exception.
           MOVE 33 TO WS-E (7).
           DISPLAY "S3=" FUNCTION EXCEPTION-STATUS.
           GOBACK.
END PROGRAM EC-BOUND-OVF.
*>--- test
*> id: pb1144_dyn_move_recreate
*> rules: [GR-8.5.1.9.6-1, GR-14.6.9.2-2, DOC-A.1-61]
*> accept: [2014]
*> portable: unverified
*>---
      >>TURN EC-BOUND-OVERFLOW CHECKING ON
      >>TURN EC-BOUND-SET CHECKING ON
      *> kb/Work PB1144 - a variable-length group MOVE RECREATES a dynamic-capacity receiving table (ISO
      *> 14.6.9.2): "The operation recreates or overwrites the receiving table with a copy of the sending
      *> table, after freeing, if applicable, all the resources previously occupied by the receiving table",
      *> and "If the receiving table is a dynamic-capacity table specifying a minimum capacity that is higher
      *> than its current capacity, further elements are created and filled with spaces until the current
      *> capacity of the table is equal to its minimum capacity" (14.6.9.4: each element space-filled).
      *> A: a 1-element sender into a FROM 3 receiver that held OL1..OL4 -> capacity 3, [AAA][   ][   ]
      *>    (the stale OL2/OL3 are freed with the old table, not kept).
      *> B: a 5-element sender -> capacity 5, the fifth element B05; then a 2-element sender -> capacity 3,
      *>    [AAA][B02][   ].
      *> C: the recreation is an IMPLICIT capacity change (8.5.1.9.4 makes SET the only explicit one), so
      *>    8.5.1.9.6 1) applies: taking R (FROM 1 TO 4) to 6 raises EC-BOUND-OVERFLOW - never the SET's
      *>    EC-BOUND-SET - and the table is exceeded (RC=6, RE(6)=007); a second such MOVE while R is
      *>    already past 4 raises nothing ("If the change in capacity was implicit and the expected
      *>    capacity had already been exceeded before the operation, no exception shall exist").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1144-DYN-MOVE-RECREATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GS.
          05 SH PIC X(2) VALUE "HH".
          05 ST PIC X(3) OCCURS DYNAMIC CAPACITY IN CA FROM 1.
       01 GM.
          05 MH PIC X(2).
          05 MT PIC X(3) OCCURS DYNAMIC CAPACITY IN CM FROM 3.
       01 S.
          05 SE PIC 9(3) OCCURS DYNAMIC CAPACITY IN SC.
       01 R.
          05 RE PIC 9(3) OCCURS DYNAMIC CAPACITY IN RC FROM 1 TO 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AAA" TO ST (1).
           MOVE "OL1" TO MT (1).
           MOVE "OL2" TO MT (2).
           MOVE "OL3" TO MT (3).
           MOVE "OL4" TO MT (4).
           SET CA TO 1.
           MOVE GS TO GM.
           DISPLAY "A=" CM "[" MT (1) "][" MT (2) "][" MT (3) "]".
           MOVE "B02" TO ST (2).
           MOVE "B03" TO ST (3).
           MOVE "B04" TO ST (4).
           MOVE "B05" TO ST (5).
           MOVE GS TO GM.
           DISPLAY "B1=" CM "[" MT (5) "]".
           SET CA TO 2.
           MOVE GS TO GM.
           DISPLAY "B2=" CM "[" MT (1) "][" MT (2) "][" MT (3) "]".
           MOVE 7 TO SE (6).
           SET LAST EXCEPTION TO OFF.
           MOVE S TO R.
           DISPLAY "C1=[" FUNCTION EXCEPTION-STATUS "]".
           DISPLAY "C2=" RC " " RE (6).
           SET LAST EXCEPTION TO OFF.
           MOVE S TO R.
           DISPLAY "C3=[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
END PROGRAM PB1144-DYN-MOVE-RECREATE.
*>--- test
*> id: pb463_dyn_implementor_maximum
*> rules: [GR-8.5.1.9.6-2, GR-14.9.39.4-38, DOC-A.1-60, DOC-A.1-62]
*> accept: [2023]
*> portable: unverified
*>---
      *> The MAXIMUM SIZE of a dynamic-length elementary item written with NO LIMIT phrase (ISO 8.5.1.10.1 -
      *> "The maximum size of a dynamic-length elementary item is smallest of:" "the value declared in the LIMIT
      *> phrase", "the largest integer that can be stored in an item of the usage specified in the PREFIXED
      *> phrase", "the maximum permitted by the implementor", with 13.18.19.4 GR2 making the absent phrase implementor-defined). The maximum is REAL
      *> (docs/CONFORMANCE.md section 7 row DOC-A.1-62), which is what bounds SET SIZE's 14.9.39.4 GR38 clamp -
      *> and it does not interfere with ordinary lengths, which is what this program pins. kb/Work PB463: the
      *> absent phrase used to mean "no bound at all", so a request past 2**32 wrapped to its low bits and one
      *> past int.MaxValue threw out of generated code.
      *> Expected values are GR37-GR39 read directly: a grow space-fills the ADDED positions and never restores
      *> truncated content; a shrink drops the trailing ones; a not-nonnegative value gives length 0 and the
      *> nonfatal EC-STORAGE-NOT-AVAIL. FUNCTION EXCEPTION-STATUS is 31 characters, spaces when none exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB463-DYN-MAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D    PIC X DYNAMIC LENGTH.
       01 WS-NEG  PIC S9    VALUE -1.
       01 WS-N    PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> 8.5.1.10.4 - the store replaces the content and the new length IS the sending length (no pad).
           MOVE "ABCDE" TO WS-D.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "MOVE LEN=" WS-N " [" WS-D "]".
      *> GR38 - 12 is at or below the maximum size, so the length is set to 12; GR39 - the seven ADDED
      *> positions are spaces. No condition exists (the negative control for an unbounded item).
           >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
           SET SIZE OF WS-D TO 12.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "GROW LEN=" WS-N " [" WS-D "] EC["
               FUNCTION EXCEPTION-STATUS "]".
      *> A shrink drops the trailing positions.
           SET SIZE OF WS-D TO 3.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "SHRINK LEN=" WS-N " [" WS-D "]".
      *> The minimum length is zero (13.18.19.4 GR1).
           SET SIZE OF WS-D TO 0.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "ZERO LEN=" WS-N " [" WS-D "]".
      *> GR39 - re-growing NEVER restores previously-truncated content: four spaces, not "ABCD".
           SET SIZE OF WS-D TO 4.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "REGROW LEN=" WS-N " [" WS-D "]".
      *> GR37 - a value that does not evaluate to a nonnegative number sets the length to 0 and sets
      *> EC-STORAGE-NOT-AVAIL, on an item with no LIMIT phrase exactly as on one with it.
           SET SIZE OF WS-D TO WS-NEG.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "NEG LEN=" WS-N " EC[" FUNCTION EXCEPTION-STATUS "]".
           >>TURN EC-STORAGE-NOT-AVAIL CHECKING OFF
           GOBACK.
END PROGRAM PB463-DYN-MAX.
