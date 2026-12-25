*>--- conformance-case
*> id: udf_per_eval
*> rules: [GR-8.8.4.13-1, GR-8.8.4.13-2, GR-14.9.13.4-4, GR-14.9.13.4-5,
*>    2014-GR-8.8.4.3-1, 2014-GR-8.8.4.3-2, 2014-GR-14.9.12.3-4,
*>    2014-GR-8.6.2-p7, 2014-GR-8.8.4.3-p1, 2002-GR-8.6.2-p7,
*>    2002-GR-8.8.4.3-1, 2002-GR-8.8.4.3-2, 2002-GR-8.8.4.3-p1]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> §2002:8.4.2.2.3 GR1 - "A function-identifier references a temporary data item whose value is
      *> determined when the function is referenced at runtime": two references in one statement are two
      *> activations; a reference in a PERFORM UNTIL condition activates each time the condition is tested
      *> (§2002:14.8.27.3 GR8); a non-first AND/OR operand activates only when short-circuit evaluation
      *> reaches it (§2002:8.8.4.3 GR1, GR2 - "if and when the conditions containing them are evaluated");
      *> an EVALUATE selection object activates only when its WHEN phrase is processed (§2002:14.8.12.3 GR4);
      *> a SEARCH WHEN condition activates per scan pass (§2002:14.8.34.3 GR1, GR4). The activation counter
      *> is EXTERNAL data shared by the function and the program. It has no VALUE clause, so its initial
      *> value is undefined (§2002:13.16.61.3 GR4: "the values of other data items and indexes are
      *> undefined"); the program sets it to zero before the first reference.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SEQ-P10UV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTR-P10UV PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 1 TO CTR-P10UV.
           COMPUTE L-R = CTR-P10UV + L-X.
           GOBACK.
       END FUNCTION SEQ-P10UV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPEREVAL-P10UV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SEQ-P10UV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTR-P10UV PIC 9(4) EXTERNAL.
       01 WS-A PIC 9(4).
       01 WS-R PIC 9(8).
       01 TAB-P10UV VALUE "010203".
          05 ROWX PIC 9(2) OCCURS 3 TIMES INDEXED BY IX.
       01  WS-R-E PIC ZZZZZZZ9.
       01  CTR-P10UV-E PIC ZZZ9.
       01  WS-A-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO CTR-P10UV.
      *>   two references in ONE statement = two activations, left to right (1 + 2)
           COMPUTE WS-R = FUNCTION SEQ-P10UV(0) + FUNCTION SEQ-P10UV(0).
           MOVE WS-R TO WS-R-E
           DISPLAY "TWO=" WS-R-E.
           MOVE CTR-P10UV TO CTR-P10UV-E
           DISPLAY "C1=" CTR-P10UV-E.
      *>   per-iteration activation in the UNTIL condition: activations 3,4 run the body; 5 exits
           MOVE 0 TO WS-A.
           PERFORM UNTIL FUNCTION SEQ-P10UV(0) >= 5
               ADD 1 TO WS-A
           END-PERFORM.
           MOVE WS-A TO WS-A-E
           DISPLAY "LOOPS=" WS-A-E.
           MOVE CTR-P10UV TO CTR-P10UV-E
           DISPLAY "C2=" CTR-P10UV-E.
      *>   §2002:8.8.4.3 GR1: the AND's right operand is skipped when the left is false
           MOVE 0 TO WS-A.
           IF WS-A = 1 AND FUNCTION SEQ-P10UV(0) = 999
               DISPLAY "NEVER-AND"
           END-IF.
           MOVE CTR-P10UV TO CTR-P10UV-E
           DISPLAY "C3=" CTR-P10UV-E.
      *>   the OR's right operand is skipped when the left is true
           IF WS-A = 0 OR FUNCTION SEQ-P10UV(0) = 999
               DISPLAY "OR-TAKEN"
           END-IF.
           MOVE CTR-P10UV TO CTR-P10UV-E
           DISPLAY "C4=" CTR-P10UV-E.
      *>   §2002:14.8.12.3 GR4: an object is evaluated only when its WHEN phrase is considered
           MOVE 77 TO WS-A.
           EVALUATE WS-A
               WHEN 1 DISPLAY "NEVER-W1"
               WHEN FUNCTION SEQ-P10UV(0) DISPLAY "NEVER-W2"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           MOVE CTR-P10UV TO CTR-P10UV-E
           DISPLAY "C5=" CTR-P10UV-E.
      *>   §2002:14.8.34.3 GR1/GR4: the WHEN re-evaluates each pass; never true -> AT END after 3 passes
           SET IX TO 1.
           SEARCH ROWX
               AT END DISPLAY "AT-END"
               WHEN ROWX(IX) = FUNCTION SEQ-P10UV(0) DISPLAY "FOUND"
           END-SEARCH.
           MOVE CTR-P10UV TO CTR-P10UV-E
           DISPLAY "C6=" CTR-P10UV-E.
           STOP RUN.
       END PROGRAM UPEREVAL-P10UV.

