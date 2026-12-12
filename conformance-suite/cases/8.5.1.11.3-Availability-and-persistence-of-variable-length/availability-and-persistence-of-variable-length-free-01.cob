*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb154_cancel_initial
*> rules: [GR-8.5.1.11.3-4, GR-14.6.2.3.2-L2.3, GR-14.9.5.4-3, GR-14.9.5.4-9]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB154IN.
      *> kb/Work PB154 - 14.9.5 GR3 via 14.6.2.3.2, the SEVEN actions on a
      *> RECURSIVE unit's STATIC working-storage: after CANCEL the next
      *> CALL finds the dynamic-capacity table at its minimum (action 6),
      *> the DYNAMIC LENGTH item at length zero (action 7), the internal
      *> file connector in no open mode (action 3 - reopening answers 00,
      *> not 41), and the BASED item's address NULL (action 5 - the leg
      *> whose static bridge the compiler previously REJECTED as
      *> RecursiveWsPointerBacked on legal source).
      *> RE-PINNED HOST-INDEPENDENTLY (kb/Work PB168): the REOPEN=00 leg
      *> alone was host-locking-dependent - on POSIX a re-registration
      *> hands back a fresh closed connector even if CANCEL's implicit
      *> close never ran; only Windows' sharing violation ('30') would
      *> discriminate. THE FLUSHED LEG PROVES THE FLUSH BY ITS EFFECT ON
      *> EVERY HOST: GROW writes a record it never closes, and reading
      *> it back means the buffered write SURVIVED CANCEL - completed by
      *> the 14.9.5.4 GR9 implicit CLOSE, with Register's displaced-
      *> connector close (the PB168 hygiene, same observable effect) as
      *> the backstop. The leg pins the OUTCOME the standard requires,
      *> not which of the two same-effect mechanisms delivered it.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MODE-W PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "GROW" TO MODE-W
           CALL "R154" USING MODE-W
           CANCEL "R154"
           MOVE "SHOW" TO MODE-W
           CALL "R154" USING MODE-W
           GOBACK.
       END PROGRAM PB154IN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R154 RECURSIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb154in.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 TBL.
          05 ELEM OCCURS DYNAMIC CAPACITY IN CAP FROM 1 PIC X.
       01 DL PIC X DYNAMIC LENGTH.
       01 B PIC X(3) BASED.
       01 P USAGE POINTER.
       LINKAGE SECTION.
       01 MODE-ARG PIC X(8).
       PROCEDURE DIVISION USING MODE-ARG.
       MAIN.
           IF MODE-ARG = "GROW    "
               MOVE "C" TO ELEM(3)
               MOVE "XYZ" TO DL
               OPEN OUTPUT F
               MOVE "FLSH" TO F-REC
               WRITE F-REC
               ALLOCATE B
               DISPLAY "GROW CAP=" CAP " LEN=" FUNCTION LENGTH(DL)
                   " FS=" FS
           ELSE
               DISPLAY "SHOW CAP=" CAP " LEN=" FUNCTION LENGTH(DL)
               OPEN INPUT F
               READ F
               DISPLAY "FLUSHED=" F-REC " " FS
               CLOSE F
               OPEN OUTPUT F
               DISPLAY "REOPEN=" FS
               CLOSE F
               SET P TO ADDRESS OF B
               IF P = NULL
                   DISPLAY "ADDR=NULL"
               ELSE
                   DISPLAY "ADDR=HELD"
               END-IF
           END-IF
           GOBACK.
       END PROGRAM R154.
*>--- test
*> id: l1_vldi_fatal_exception_resumed
*> rules: [GR-8.5.1.11.3-5]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 8.5.1.11.3 5) - a fatal exception that is RESUMEd leaves
      *> the program's variable-length items as they were
      *> Resources "may be freed automatically when ... 5) the program
      *> containing the data item encounters a fatal exception", but
      *> "The persistence of a variable-length data item is the same as
      *> that of a non-variable-length data item": when execution goes
      *> on after the exception, the dynamic table and the
      *> dynamic-length item still hold their values.
      *>
      *> THE RULES.
      *> 14.7.5 (no SIZE ERROR phrase): "if the divisor in a divide
      *>   operation or the DIVIDE statement is zero, the
      *>   EC-SIZE-ZERO-DIVIDE exception condition is set to exist" and
      *>   processing proceeds per 14.6.13.1.3.        OK  14.7.5 2)
      *> Table 13: EC-SIZE-ZERO-DIVIDE is Fatal.       OK  14.6.13.1.6
      *> 14.6.13.1.3 5): checking is enabled (>>TURN) and a USE
      *>   declarative names the exception, so the declarative runs;
      *>   only if it "completes normally" is the run unit terminated.
      *>   NOTE 2: "The user is able to continue by using a RESUME
      *>   statement".                                 OK  14.6.13.1.3 5)
      *> 14.6.13.1.2 1): executing RESUME means the declarative does
      *>   not complete normally.                      OK  14.6.13.1.2 1)
      *> 14.9.33.4 GR2 a): RESUME AT NEXT STATEMENT continues after the
      *>   DIVIDE.                                     OK  14.9.33.4 2) a)
      *> 8.6.4: a non-initial program's working storage is static.
      *> 8.5.1.9.1: no FROM, no VALUE - initial capacity 0; the MOVEs
      *>   to TE (1) and TE (2) raise it to 2 (8.5.1.9.3).
      *> 8.5.1.10.4 / 15.50.4 GR6: MOVE "ABCD" makes the length 4.
      *> Do not use ON SIZE ERROR: with that phrase 14.7.5 handles the
      *> size error condition and no fatal EC-SIZE-ZERO-DIVIDE exists.
      *> Q, the DIVIDE's receiving operand, is never displayed.
      *>
      *> DERIVATION (N is PIC 99).
      *> FATAL            the declarative runs for the zero divisor.
      *> CAP=02 111222    the table is unchanged after the exception.
      *> D=[ABCD] 04      the dynamic-length item is unchanged.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1VL5F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 TE PIC 9(3) OCCURS DYNAMIC CAPACITY IN TCAP.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 10.
       01 Z PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 7.
       01 N PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       H-P.
           DISPLAY "FATAL".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 111 TO TE (1).
           MOVE 222 TO TE (2).
           MOVE "ABCD" TO D.
           DIVIDE Z INTO Q.
           MOVE TCAP TO N.
           DISPLAY "CAP=" N " " TE (1) TE (2).
           MOVE FUNCTION LENGTH (D) TO N.
           DISPLAY "D=[" D "] " N.
           GOBACK.
END PROGRAM L1VL5F.
*>--- test
*> id: l1_vldi_reduce_regrow
*> rules: [GR-8.5.1.11.3-6, GR-8.5.1.11.3-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:8.5.1.11.3 GR6 — freeing on reduction never alters results
      *> A dynamic-capacity table reduced explicitly (SET) and then
      *>     grown
      *> again, explicitly (SET UP) and implicitly (a receiving
      *>     subscript
      *> past the capacity), never resurrects a deleted occurrence; a
      *> dynamic-length item overwritten by a shorter value keeps none
      *>     of
      *> the old content; a table implicitly reduced AND overwritten
      *> by a variable-length group MOVE never resurrects a freed
      *> element either (rule 6 implicit table branch, rule 7 table
      *> branch).
      *>
      *> THE RULES.
      *> §2023:8.5.1.11.3: resources "may be freed automatically when: ...
      *>   6) the variable-length data item is explicitly or implicitly
      *>   reduced in size; 7) the variable-length data item is
      *>   overwritten with a new value.  The actual time when the
      *>   resources used by a variable-length data item are freed is
      *>   implementor-defined." with "this has no effect on the results
      *>   of the execution of the program."
      *>   OK  §2023:8.5.1.11.3 6) / 7) / persistence paragraph
      *> §2023:8.5.1.9.4: "If the capacity of the table is thereby reduced,
      *>   the appropriate number of higher occurrences is deleted and
      *>   any resources they were using are freed."    OK  §2023:8.5.1.9.4
      *> §2023:14.9.39.4 GR30: a) TO sets the new capacity; b) UP adds;
      *>   c) DOWN subtracts; "If the new capacity of the table is
      *>     greater
      *>   than the previous current capacity, new occurrences are
      *>     created
      *>   and are initialized as described in 8.5.1.9.5". OK §2023:14.9.39.4
      *>     30)
      *> §2023:8.5.1.9.3: a receiving subscript past the capacity creates the
      *>   element and raises the capacity; "new intermediate
      *>     occurrences
      *>   are implicitly created."                       OK  §2023:8.5.1.9.3
      *> §2023:8.5.1.9.5: with INITIALIZED, items "not referenced as
      *>     receiving
      *>   operands in a statement that creates new elements ... are
      *>     first
      *>   initialized as though they had been the subject of a
      *>     statement
      *>   of the form INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO
      *>   DEFAULT".                                       OK
      *>     §2023:8.5.1.9.5
      *> §2023:14.9.20.4 GR5c.3 (DEFAULT is specified) / GR6 c): TE has
      *>   no VALUE clause, so it does not qualify through the VALUE
      *>   phrase, and its sender is the numeric default, figurative
      *>   ZEROES -> 000.
      *> §2023:8.5.1.9.1: FROM 1 makes the initial capacity 1 and the minimum
      *>   1 (§2023:13.18.38.4 GR16); no TO phrase, so no EC-BOUND-SET.
      *> §2023:8.5.1.10.4: "The new length of the dynamic-length elementary
      *>   item is determined by the length of new content"; §2023:15.50.4
      *>   GR6: FUNCTION LENGTH returns that current length.
      *>
      *> DERIVATION (N is PIC 99).
      *> A=04 111222333444  four receiving MOVEs grow the table 1->4.
      *> B=02 111222        SET TCAP TO 2 deletes occurrences 3 and 4.
      *> C=04 111222000000  SET TCAP UP BY 2 creates occurrences 3 and 4
      *>                    afresh, initialized to ZEROES - never the
      *>                    deleted 333 / 444.
      *> D=01 111           SET TCAP DOWN BY 3: 4 - 3 = 1 (the minimum).
      *> E=03 111000999     MOVE 999 TO TE (3) creates element 3 and the
      *>                    intermediate element 2; element 2 is not a
      *>                    receiving operand, so it is initialized to
      *>                    000 - never the deleted 222.
      *> F=[XY] 02          "XY" overwrites "ABCDEFGHIJ": length 2, and
      *>                    no trace of the longer old value.
      *> G=01 888           MOVE GS TO GR implicitly reduces RE from
      *>                    capacity 3 to 1 and overwrites it: 14.6.9.2
      *>                    "recreates or overwrites the receiving
      *>                    table with a copy of the sending table,
      *>                    after freeing, if applicable, all the
      *>                    resources previously occupied by the
      *>                    receiving table".  The groups are
      *>                    compatible: the tables correspond at byte
      *>                    0 and match (3-byte numeric elements),
      *>                    8.5.1.12.1-.3.  RE has no FROM phrase, so
      *>                    no minimum capacity and no space fill.
      *>                    Element 1 gets 888 by the MOVE rules.
      *>                                     OK  14.6.9.2 / 8.5.1.12.2-.3
      *> H=03 888000999     MOVE 999 TO RE (3) creates element 3 and
      *>                    the intermediate element 2 (8.5.1.9.3);
      *>                    INITIALIZED makes element 2 ZEROES
      *>                    (8.5.1.9.5) - never the freed 666.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1VL6A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 TE PIC 9(3) OCCURS DYNAMIC CAPACITY IN TCAP FROM 1
                INITIALIZED.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 20.
       01 GS.
          05 SE PIC 9(3) OCCURS DYNAMIC CAPACITY IN SCAP.
       01 GR.
          05 RE PIC 9(3) OCCURS DYNAMIC CAPACITY IN RCAP
                INITIALIZED.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 111 TO TE (1).
           MOVE 222 TO TE (2).
           MOVE 333 TO TE (3).
           MOVE 444 TO TE (4).
           MOVE TCAP TO N.
           DISPLAY "A=" N " " TE (1) TE (2) TE (3) TE (4).
           SET TCAP TO 2.
           MOVE TCAP TO N.
           DISPLAY "B=" N " " TE (1) TE (2).
           SET TCAP UP BY 2.
           MOVE TCAP TO N.
           DISPLAY "C=" N " " TE (1) TE (2) TE (3) TE (4).
           SET TCAP DOWN BY 3.
           MOVE TCAP TO N.
           DISPLAY "D=" N " " TE (1).
           MOVE 999 TO TE (3).
           MOVE TCAP TO N.
           DISPLAY "E=" N " " TE (1) TE (2) TE (3).
           MOVE "ABCDEFGHIJ" TO D.
           MOVE "XY" TO D.
           MOVE FUNCTION LENGTH (D) TO N.
           DISPLAY "F=[" D "] " N.
           MOVE 555 TO RE (1).
           MOVE 666 TO RE (2).
           MOVE 777 TO RE (3).
           MOVE 888 TO SE (1).
           MOVE GS TO GR.
           MOVE RCAP TO N.
           DISPLAY "G=" N " " RE (1).
           MOVE 999 TO RE (3).
           MOVE RCAP TO N.
           DISPLAY "H=" N " " RE (1) RE (2) RE (3).
           GOBACK.
END PROGRAM L1VL6A.
*>--- test
*> id: set_size
*> rules: [GR-8.5.1.11.3-6, SR-14.9.39.3-33, SR-14.9.39.3-34, GR-14.9.39.4-38, GR-14.9.39.4-39]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 2023 §2023:14.9.39 Format 16 — SET [SIZE OF] data-name TO n sets the current length of a DYNAMIC LENGTH
      *> elementary item. GR38 sets the length; GR39 initializes the positions ADDED when growing to SPACES (it
      *> NEVER restores previously-truncated content); shrinking drops the trailing positions. The program is
      *> deliberately shrink-then-grow (5→3→6) so the grown positions must be fresh spaces, not the dropped "LO".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SET-SIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D  PIC X DYNAMIC LENGTH.
       01 WS-N  PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-D.
           DISPLAY "A[" WS-D "]".
           SET SIZE OF WS-D TO 3.
           DISPLAY "B[" WS-D "]".
           SET SIZE OF WS-D TO 6.
           DISPLAY "C[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "LEN=" WS-N.
           GOBACK.
END PROGRAM SET-SIZE.
*>--- test
*> id: dynamic_length_item
*> rules: [GR-8.5.1.11.3-7, SR-13.18.19.3-3, GR-13.18.19.4-1, GR-14.9.25.4-8, RV-15.50.4-6]
*> accept: [2014]
*> portable: unverified
*>---
      *> DYNAMIC LENGTH elementary items (ISO 8.5.1.10 / 13.18.19, COBOL-2014):
      *> a variable-length, minimum-length-zero PIC X string. The current
      *> length varies with each receiving MOVE (8.5.1.10.4 — new length =
      *> sending length); FUNCTION LENGTH returns the current length (15.50.4
      *> r6). Exercises a short literal, a longer literal, a MOVE from a fixed
      *> item, and an empty (zero-length) result. Typed-native: the item IS a
      *> native string, never a byte window.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-LENGTH-ITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D  PIC X DYNAMIC LENGTH LIMIT IS 30.
       01 WS-S  PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-N  PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HI" TO WS-D.
           DISPLAY "1[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "1LEN=" WS-N.
           MOVE "A LONGER VALUE" TO WS-D.
           DISPLAY "2[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "2LEN=" WS-N.
           MOVE WS-S TO WS-D.
           DISPLAY "3[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "3LEN=" WS-N.
           MOVE "" TO WS-D.
           DISPLAY "4[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "4LEN=" WS-N.
           GOBACK.
END PROGRAM DYN-LENGTH-ITEM.
