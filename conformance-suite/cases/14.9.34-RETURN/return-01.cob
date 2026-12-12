      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb350_return_at_end_required_85
      *> rules: [FMT-14.9.34.2, 1985-GR-XI.4.3.4-4]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.34.2 at --std 85 — the SAME mandatory AT END phrase, at the OLDEST edition WiseOwl COBOL
      *> compiles. The rule is a property of the printed general format, which brackets [ NOT AT END … ] and
      *> [ END-RETURN ] and leaves the AT END line unbracketed; §2023:5.2.6.2 makes brackets the only convention
      *> that makes a portion omissible, so nothing about the rule is edition-dependent and COBOL1850
      *> screens it at every edition (kb/Work PB350). This is the 85 ACCEPT side; the reject side is
      *> conformance-suite/cases/14.9.34-RETURN/pb350-return-without-at-end.cob, whose reject-at header names all four.
      *>
      *> ⚠ DELIBERATELY NORMAL ORDER ONLY. The 2023 twin (pb350_return_at_end_required.cob) carries the
      *> §2023:14.9.34.3 SR4 reversed spelling; this one does not, so that an 85 red here can only mean the AT END
      *> screen misfired and never that the reversed order is being adjudicated at the same time.
      *>
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · §2023:14.9.40.4 GR8a: the ASCENDING key returns "the record containing the key data item with the
      *>    lower value … first" — released 3/CCC, 1/AAA, 2/BBB, so the drain returns AAA, BBB, CCC.
      *>  · §2023:14.9.34.4 GR4: each successful return transfers control to imperative-statement-2 "if specified"
      *>    — it is, so A=AAA / A=BBB / A=CCC print from the NOT AT END arm.
      *>  · §2023:14.9.34.4 GR3: the fourth execution sets the at end condition, transfers to imperative-statement-1
      *>    (which sets the flag), and on return from it transfers to the end of the RETURN statement, so the
      *>    PERFORM UNTIL re-tests the flag and the loop ends. The record area is undefined once the at end
      *>    condition exists, so nothing after the loop reads S1-T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB350A85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO "pb350a85-w1".
       DATA DIVISION.
       FILE SECTION.
       SD SF1.
       01 S1-REC.
          05 S1-K PIC 9.
          05 S1-T PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF1 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-1.
           SORT SF1 ON ASCENDING KEY S1-K
               INPUT PROCEDURE IS FEED-1
               OUTPUT PROCEDURE IS DRAIN-1.
           DISPLAY "DONE".
           EXIT PROGRAM.
       FEED-1.
           MOVE 3 TO S1-K MOVE "CCC" TO S1-T RELEASE S1-REC.
           MOVE 1 TO S1-K MOVE "AAA" TO S1-T RELEASE S1-REC.
           MOVE 2 TO S1-K MOVE "BBB" TO S1-T RELEASE S1-REC.
       DRAIN-1.
           PERFORM UNTIL WS-EOF1 = "Y"
               RETURN SF1 RECORD
                   AT END MOVE "Y" TO WS-EOF1
                   NOT AT END DISPLAY "A=" S1-T
               END-RETURN
           END-PERFORM.
       END PROGRAM PB350A85.
      *>--- test
      *> id: pb351_delimited_conditional_operand
      *> rules: [FMT-14.9.34.2, FMT-14.9.37.2, 1985-FMT-VI.6.22.2, 1985-GR-XI.4.3.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB351. ISO 14.5.1 at --std 85, the edition the rule entered with the explicit scope
      *> terminators: "An imperative statement specifies an unconditional action to be taken by the runtime
      *> element or is a conditional statement that is delimited by its explicit scope terminator", and "Any
      *> statement with a conditional phrase that is not terminated by its explicit scope terminator is a
      *> conditional statement." So a conditional statement IS admissible as an imperative-statement operand
      *> once it is closed by its END- terminator - this golden writes one in each kind of phrase operand - and
      *> IF's statement-1 is the one operand that may END in an undelimited conditional statement (14.9.19.3
      *> SR1: "either one or more imperative statements or a conditional statement optionally preceded by one
      *> or more imperative statements"). The reject side is negative/pb351-*.
      *>
      *> DERIVATION - every expected line follows from the rule text, nothing from the compiler.
      *>  1. ADD 1 TO X (PIC 9, value 9): the sum 10 does not fit, a size error (14.7.5) - the ON SIZE ERROR
      *>     operand runs, its delimited IF takes N = 1: SIZE-1. X keeps 9 (14.7.5 GR3).
      *>  2. SEARCH K from IX = 1 over 1,2,3: WHEN K (IX) = 2 is true at occurrence 2, so the delimited IF
      *>     compares IX (occurrence number 2) with 2: FOUND-AT-2.
      *>  3. EVALUATE N, WHEN 1: the delimited IF takes ELSE (X = 9): X-NONZERO, and END-IF closed the IF,
      *>     so the next imperative of the same WHEN operand runs too: AFTER-IF.
      *>  4. PERFORM 2 TIMES ADD 5 TO X ... END-ADD: 9 + 5 = 14 does not fit, twice: OVF, OVF.
      *>  5. IF N = 1 with statement-1 = an imperative DISPLAY then the undelimited conditional ADD: the DISPLAY
      *>     runs (IMPERATIVE-FIRST), then ADD 1 TO X is a size error again (X is 9): COND-LAST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB351P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 N PIC 9 VALUE 1.
       01 T.
          05 K PIC 9 OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123" TO T.
           ADD 1 TO X
               ON SIZE ERROR
                   IF N = 1
                       DISPLAY "SIZE-1"
                   ELSE
                       DISPLAY "SIZE-OTHER"
                   END-IF
               NOT ON SIZE ERROR
                   DISPLAY "NO-SIZE"
           END-ADD.
           SET IX TO 1.
           SEARCH K
               AT END DISPLAY "NOT-FOUND"
               WHEN K (IX) = 2
                   IF IX = 2 DISPLAY "FOUND-AT-2" END-IF
           END-SEARCH.
           EVALUATE N
               WHEN 1
                   IF X = 0
                       DISPLAY "X-ZERO"
                   ELSE
                       DISPLAY "X-NONZERO"
                   END-IF
                   DISPLAY "AFTER-IF"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           PERFORM 2 TIMES
               ADD 5 TO X ON SIZE ERROR DISPLAY "OVF" END-ADD
           END-PERFORM.
           IF N = 1
               DISPLAY "IMPERATIVE-FIRST"
               ADD 1 TO X ON SIZE ERROR DISPLAY "COND-LAST".
           EXIT PROGRAM.
       END PROGRAM PB351P.
      *>--- test
      *> id: pb722_return_into_flow_ec
      *> rules: [GR-14.9.34.4-1, GR-14.9.34.4-3, GR-14.9.34.4-5]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB722 (campaign PB3353): RETURN ... INTO's OWN exception
      *> conditions, with a USE declarative.  ISO §2023:14.9.34.4 GR1: "A
      *> RETURN statement may be executed only when it is within the
      *> range of an output procedure being executed by a MERGE or SORT
      *> statement that references file-name-1.  If it is executed at any
      *> other time, the EC-FLOW-RETURN exception condition is set to
      *> exist."  GR3: "After the execution of imperative-statement-1 in
      *> the AT END phrase, no RETURN statement may be executed as part of
      *> the current output procedure.  If such a RETURN statement is
      *> executed, the EC-SORT-MERGE-RETURN exception condition is set to
      *> exist".  Both are Table 13 fatal; the declarative runs under
      *> CHECKING ON and RESUME AT NEXT STATEMENT continues after the
      *> offending statement (§2023:14.6.13.1.3 GR5, NOTE 2) -- except that a
      *> RESUME is a not-normal completion (§2023:14.6.13.1.2 GR1), which
      *> terminates the SORT whose output procedure raised it
      *> (§2023:14.9.40.4 GR17), so nothing after leg D's offending RETURN
      *> runs inside that procedure.  Nothing of a
      *> RETURN with an INTO phrase happens for such a RETURN: GR5 b) "The
      *> implied MOVE statement does not occur if the execution of the
      *> RETURN statement was unsuccessful", and neither AT END nor NOT AT
      *> END runs.  The receiver is X(12) JUSTIFIED RIGHT holding "KEEP",
      *> so a move of the record area (still "K01PQRST") would show.  The
      *> declarative-LESS fatal arm and the checking-OFF arm are asserted
      *> with their exit codes by ReturnIntoExceptionPathTests (a corpus
      *> golden must exit 0).
      *> LEG D - EC-SORT-MERGE-RETURN.  RETURN 1 succeeds, RETURN 2 finds
      *> the end (AT END runs), RETURN 3 is the offending one: the
      *> declarative prints HANDLED and the receiver ("KEEP": the raise
      *> precedes the move); the RESUME ends the SORT, so neither phrase
      *> and not "D3-AFTER" runs, and MAIN's "DONE" shows "KEEP" too.
      *> LEG E - EC-FLOW-RETURN.  MAIN executes the RETURN with no SORT
      *> active: the declarative runs, neither phrase runs, the receiver
      *> keeps "KEEP".
       >>TURN EC-FLOW-RETURN EC-SORT-MERGE-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB722R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb722r2s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SRTF RECORD IS VARYING IN SIZE FROM 3 TO 20
              DEPENDING ON WS-SLEN.
       01 S-REC.
          05 S-KEY PIC X(3).
          05 S-DATA PIC X(17).
       WORKING-STORAGE SECTION.
       01 WS-SLEN PIC 9(4) VALUE 8.
       01 WS-J12 PIC X(12) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RETURN
               EC-SORT-MERGE-RETURN.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS
               " R=[" WS-J12 "]".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "KEEP" TO WS-J12.
           RETURN SRTF INTO WS-J12
               AT END DISPLAY "E-ATEND"
               NOT AT END DISPLAY "E-NOTATEND"
           END-RETURN.
           DISPLAY "E-AFTER R=[" WS-J12 "]".
           SORT SRTF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-ONE
               OUTPUT PROCEDURE IS OUT-D.
           DISPLAY "DONE R=[" WS-J12 "]".
           GOBACK.
       IN-ONE SECTION.
       IN-ONE-P.
           MOVE 8 TO WS-SLEN.
           MOVE "K01" TO S-KEY.
           MOVE "PQRST" TO S-DATA.
           RELEASE S-REC.
       OUT-D SECTION.
       OUT-D-P.
           RETURN SRTF INTO WS-J12
               AT END DISPLAY "D1-ATEND"
               NOT AT END DISPLAY "D1-NOTATEND R=[" WS-J12 "]"
           END-RETURN.
           RETURN SRTF INTO WS-J12
               AT END DISPLAY "D2-ATEND"
           END-RETURN.
           MOVE "KEEP" TO WS-J12.
           RETURN SRTF INTO WS-J12
               AT END DISPLAY "D3-ATEND"
               NOT AT END DISPLAY "D3-NOTATEND"
           END-RETURN.
           DISPLAY "D3-AFTER R=[" WS-J12 "]".
       END PROGRAM PB722R2.
      *>--- test
      *> id: pb722_return_into_unsuccessful
      *> rules: [GR-14.9.34.4-4, GR-14.9.34.4-5]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB722 (campaign PB3353: the abnormal path of RETURN ... INTO).
      *> ISO §2023:14.9.34.4 GR5b: "The implied MOVE statement does not occur
      *> if the execution of the RETURN statement was unsuccessful. Item
      *> identification of the data item referenced by identifier-1 is
      *> done after the record has been read and immediately before it is
      *> moved to the data item."  GR3: "When the at end condition
      *> exists, execution of the RETURN statement is unsuccessful and
      *> the contents of the record area ... are undefined."  GR4: "after
      *> the record is made available and after executing any implicit
      *> move resulting from the presence of an INTO phrase, control is
      *> transferred to imperative-statement-2".  This is the RETURN twin
      *> of l1_read_into_unsuccessful (READ ... INTO, §2023:14.9.30.4 GR5); the
      *> success-path size witness is pb339_into_current_record leg G.
      *>
      *> LEG A - SUCCESS, MOVE BEFORE NOT AT END.  The SD record is the
      *> eight bytes "K01PQRST"; the receiver is X(12) JUSTIFIED RIGHT, so
      *> the current record (GR5 b), size by the RECORD clause) lands
      *> right-aligned.  The NOT AT END arm (GR4) already sees it, and the
      *> record stays available in the record area too.
      *> LEG B - CONTENT UNCHANGED.  The receiver holds "KEEP" (right
      *> aligned by its JUSTIFIED clause) immediately before the RETURN
      *> that finds no next record.  GR5 b) requires it back untouched; an
      *> implementation that ran the move anyway would hand over the
      *> record area, which still holds "K01PQRST" (GR3 leaves it
      *> undefined, so any other value fails the rule).
      *> LEG C - ITEM IDENTIFICATION.  The receiver is TE(IDX), IDX = 5
      *> over a 3-occurrence table, so identifying it sets
      *> EC-BOUND-SUBSCRIPT (§2023:8.4.2.3.4 GR2, Table 13 fatal).  C1 is a
      *> successful RETURN: identification is done "after the record has
      *> been read and immediately before it is moved", so the declarative
      *> MUST run - the positive control proving it is armed.  Its RESUME
      *> is a not-normal completion (§2023:14.6.13.1.2 GR1), so the SORT whose
      *> output procedure raised it is terminated (§2023:14.9.40.4 GR17: "If a
      *> USE procedure invoked while a format 1 SORT statement is active
      *> does not complete normally, the SORT statement is terminated"):
      *> "C1-RETURNED" never prints and control resumes at "C1-SORT-END".
      *> C2 is a RETURN that finds the file empty (the input procedure
      *> releases nothing): the move does not occur, so no "IDENT=" line
      *> may stand between "C2-ATEND" and "C2-RETURNED", and the SORT ends
      *> normally.  The last MOVE shows the declarative is still armed.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB722R1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb722r1s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SRTF RECORD IS VARYING IN SIZE FROM 3 TO 20
              DEPENDING ON WS-SLEN.
       01 S-REC.
          05 S-KEY PIC X(3).
          05 S-DATA PIC X(17).
       WORKING-STORAGE SECTION.
       01 WS-SLEN PIC 9(4) VALUE 8.
       01 WS-J12 PIC X(12) JUSTIFIED RIGHT.
       01 WS-T PIC X(8).
       01 WS-LEG PIC XX.
       01 TBL.
          05 TE PIC X(8) OCCURS 3 TIMES.
       01 IDX PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "IDENT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT SRTF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-ONE
               OUTPUT PROCEDURE IS OUT-AB.
           MOVE "C1" TO WS-LEG.
           SORT SRTF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-ONE
               OUTPUT PROCEDURE IS OUT-C.
           DISPLAY WS-LEG "-SORT-END".
           MOVE "C2" TO WS-LEG.
           SORT SRTF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-NONE
               OUTPUT PROCEDURE IS OUT-C.
           DISPLAY WS-LEG "-SORT-END".
           MOVE TE (IDX) TO WS-T.
           DISPLAY "DONE".
           GOBACK.
       IN-ONE SECTION.
       IN-ONE-P.
           MOVE 8 TO WS-SLEN.
           MOVE "K01" TO S-KEY.
           MOVE "PQRST" TO S-DATA.
           RELEASE S-REC.
       IN-NONE SECTION.
       IN-NONE-P.
           CONTINUE.
       OUT-AB SECTION.
       OUT-AB-P.
           MOVE ALL "." TO WS-J12.
           RETURN SRTF INTO WS-J12
               AT END DISPLAY "A-ATEND"
               NOT AT END DISPLAY "A-NOTATEND=[" WS-J12 "]"
           END-RETURN.
           DISPLAY "A-AREA=[" S-REC (1:8) "]".
           MOVE "KEEP" TO WS-J12.
           RETURN SRTF INTO WS-J12
               AT END DISPLAY "B-ATEND"
           END-RETURN.
           DISPLAY "B=[" WS-J12 "]".
       OUT-C SECTION.
       OUT-C-P.
           RETURN SRTF INTO TE (IDX)
               AT END DISPLAY WS-LEG "-ATEND"
           END-RETURN.
           DISPLAY WS-LEG "-RETURNED".
       END PROGRAM PB722R1.
      *>--- test
      *> id: pb5077-return-into-own-record-area
      *> rules: [GR-14.9.34.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5077 - 1985:XI.4.3.3 SR1: "The storage area associated with identifier-1 and the record area associated with file-name-1
      *>   must not be the same storage area." (cite.py: OK); 2002:14.8.32.2 SR1 says the same with "shall".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5077N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5077N5.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05  SK PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN-PARA.
           SORT SF ASCENDING KEY SK
               INPUT PROCEDURE IS IN-SECT
               OUTPUT PROCEDURE IS OUT-SECT.
           STOP RUN.
       IN-SECT SECTION.
       IN-PARA.
           MOVE "BBBB" TO SK.
           RELEASE SR.
       OUT-SECT SECTION.
       OUT-PARA.
           RETURN SF INTO SR AT END DISPLAY "E".
      *>--- test
      *> id: pb5386_return_into_subscript_after_return
      *> rules: [GR-14.9.34.4-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5386. RETURN ... INTO identifier-1 identifies
      *> identifier-1 after the record is returned: "Item
      *> identification of the data item referenced by identifier-1
      *> is done after the record has been read and immediately before
      *> it is moved to the data item" (ISO 14.9.34.4 GR5 b); in 1985
      *> "Any subscripting associated with identifier-1 is evaluated
      *> after the record has been read", XI.4.3.4 GR6b). The
      *> subscript SEQ is in the returned record, so each record goes
      *> to the element its OWN SEQ selects: A3 to WE (3), B1 to
      *> WE (1), C2 to WE (2). The SD's two record descriptions make
      *> SEQ a window of the shared record area, the subscript form
      *> that was evaluated before the RETURN and stored each record
      *> into the element the PREVIOUS record selected (WT[C2..B1]).
      *> The fourth RETURN is at end, so its INTO move does not occur
      *> and WN keeps its value (GR5 b: "The implied MOVE statement
      *> does not occur if the execution of the RETURN statement was
      *> unsuccessful").
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5386RT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05 K1 PIC X.
           05 SEQ PIC 9.
       01  SR-LONG PIC X(6).
       WORKING-STORAGE SECTION.
       01  WT.
           05 WE PIC X(2) OCCURS 3 VALUE "..".
       01  WN PIC X(6) VALUE "INIT".
       PROCEDURE DIVISION.
       MS SECTION.
       M1.
           SORT SF ON ASCENDING KEY K1
               INPUT PROCEDURE IS IS1
               OUTPUT PROCEDURE IS OS1.
           DISPLAY "WT[" WT "] WN[" WN "]".
           EXIT PROGRAM.
       IS1 SECTION.
       I1.
           MOVE "B1" TO SR. RELEASE SR.
           MOVE "A3" TO SR. RELEASE SR.
           MOVE "C2XYZW" TO SR-LONG. RELEASE SR-LONG.
       OS1 SECTION.
       O1.
           MOVE 1 TO SEQ.
           PERFORM 3 TIMES
             RETURN SF INTO WE (SEQ) AT END DISPLAY "EARLY END"
             END-RETURN
           END-PERFORM.
           RETURN SF INTO WN AT END DISPLAY "AT END"
           END-RETURN.
       END PROGRAM PB5386RT.
      *>--- test
      *> id: pb5412-return-into-one-occurrence-element
      *> rules: [GR-14.9.34.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5412 - 1985:XI.4.3.3 SR1: "The storage area associated
      *>   with identifier-1 and the record area associated with file-name-1
      *>   must not be the same storage area." SE (1), the only occurrence
      *>   of a table that is the whole of the SD's second record, is the
      *>   record area; refused COBOL6827 at 85 and 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5412N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5412N3.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05 SK PIC X(4).
       01  ST.
           05 SE PIC X(4) OCCURS 1 TIMES.
       PROCEDURE DIVISION.
       M0 SECTION.
       M1.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS I0
               OUTPUT PROCEDURE IS O0.
           STOP RUN.
       I0 SECTION.
       I1.
           MOVE "AAAA" TO SR.
           RELEASE SR.
       O0 SECTION.
       O1.
           RETURN SF INTO SE (1) AT END CONTINUE END-RETURN.
      *>--- test
      *> id: pb236-return-file-not-sd
      *> rules: [SR-14.9.34.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB236 - ISO 14.9.34.3 SR1: "File-name-1 shall be described by a sort-merge file description entry
      *> in the data division." F-IN has an FD. Also behind a GO TO, for the reason the RELEASE twin gives.
      *> This site used to conflate TWO verdicts in one test: `!FilesByName.TryGetValue(...) || !file.IsSortMerge`
      *> answered "there is no such file-name" (8.4.2.1) and "the file exists but is under an FD" (14.9.34.3 SR1)
      *> with the same message. They are different diagnoses; the undeclared case is now COBOL1639.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB236RETNOSD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IN ASSIGN TO "pb236retnosd.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-IN.
       01 F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           GO TO SKIPPER.
           RETURN F-IN INTO WS-REC AT END CONTINUE END-RETURN.
       SKIPPER.
           STOP RUN.
      *>--- test
      *> id: pb6488-s2-return-not-sd-2002
      *> rules: [SR-14.9.34.3-1]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of pb236-return-file-not-sd, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB236 - ISO 14.9.34.3 SR1: "File-name-1 shall be described by a sort-merge file description entry
      *> in the data division." F-IN has an FD. Also behind a GO TO, for the reason the RELEASE twin gives.
      *> This site used to conflate TWO verdicts in one test: `!FilesByName.TryGetValue(...) || !file.IsSortMerge`
      *> answered "there is no such file-name" (8.4.2.1) and "the file exists but is under an FD" (14.9.34.3 SR1)
      *> with the same message. They are different diagnoses; the undeclared case is now COBOL1639.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2RETURNNOTSD2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IN ASSIGN TO "pb236retnosd.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-IN.
       01 F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           GO TO SKIPPER.
           RETURN F-IN INTO WS-REC AT END CONTINUE END-RETURN.
       SKIPPER.
           STOP RUN.
