*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3542_item8_not_after_an_on_exception_phrase
*> rules: [GR-14.6.13.1.3-1, GR-14.6.13.1.3-8, GR-14.9.10.4-20]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3542 (its sibling arm, found on the way) - a fatal condition that the statement's
      *> own conditional phrase processes runs no item 8 ROLLBACK:
      *>   cite.py: OK 14.6.13.1.3 1) "If a conditional phrase without the NOT phrase is specified in
      *>   the interrupted statement and the rules for that statement indicate that the fatal
      *>   exception condition is to be processed by the conditional phrase, the procedures for
      *>   nonfatal exceptions as specified in 14.6.13.1.4, Nonfatal exception conditions, apply."
      *>   cite.py: OK 14.9.10.4 20) c) "If the ON EXCEPTION phrase is specified in the DELETE FILE
      *>   statement, any applicable exception processing statements are not executed and control
      *>   is transferred to the imperative-statement-3 specified in the ON EXCEPTION phrase."
      *>   cite.py: OK 14.9.10.4 13) "If the file is open the I-O status value in the file
      *>   connector referenced by file-name-1 is set to '41'."
      *> RELF is open, so DELETE FILE RELF answers '41' (fatal), and its ON EXCEPTION phrase takes
      *> it: item 1 applies and item 8 is not reached. Expected: the phrase sees '41'; WS-COUNT
      *> keeps 0002, FS keeps '41', and record 2 is still in the file. The defect rolled back after
      *> the phrase (0001, '00', record 2 absent).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3542OE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3542oe.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           DELETE FILE RELF
               ON EXCEPTION DISPLAY "ON EXCEPTION FS=" FS
           END-DELETE
           DISPLAY "AFTER DELETE COUNT=" WS-COUNT " FS=" FS
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
END PROGRAM P3542OE.
*>--- test
*> id: pb233_call_exception_partition
*> rules: [GR-14.6.13.1.3-1, GR-14.9.4.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB233 - ISO 14.9.4.4 GR3h routes a FAILED ACTIVATION three ways, and the emitted CALL used
      *> to conflate the three facts the routing turns on. This golden pins the clean-running arms; the
      *> abnormal-termination arms (which a corpus golden cannot express) are
      *> ExceptionConditionConformanceTests.CallNotOnExceptionOnly_ActivationFails_TerminatesLikeAPhraselessCall,
      *> .CallOnException_IsIgnoredWhenTheFailureIsTheCalleesOwn and .CallOnException_IsNotEnteredByFunctionNotFound.
      *>
      *> A - GR3h item 2, FIRST disjunct: "If checking for the exception condition is enabled, and if the
      *>     exception condition is one of the EC-PROGRAM or EC-EXTERNAL exception conditions and an ON
      *>     EXCEPTION phrase is NOT specified ... any applicable exception processing statements are
      *>     executed. If control is returned from these statements, control is then transferred to the end of
      *>     the CALL statement." NOT ON EXCEPTION is not an ON EXCEPTION phrase - 14.6.13.1.3 #1 admits only
      *>     "a conditional phrase WITHOUT the NOT phrase" - so the declarative runs and, control having
      *>     returned to the END of the CALL, imperative-statement-2 does NOT. Before PB233 the mere presence
      *>     of the NOT phrase captured the failure: no declarative, no diagnostic, no termination.
      *> B - GR3h item 1 with the phrase present: "control is transferred to imperative-statement-1", and
      *>     14.6.13.1.3 #1 makes the conditional phrase win over the declarative even under enabled checking.
      *>     So B-DECL is NOT displayed - the same declarative that fired for A stands down here.
      *> C - GR3i on a SUCCESSFUL call: "control is transferred to the end of the CALL statement or, if the
      *>     NOT ON EXCEPTION phrase is specified, to imperative-statement-2".
      *> D - 8.4.3.2.4 GR6b -> GR6f: a user-function locate miss sets EC-FUNCTION-NOT-FOUND and "any
      *>     declarative ... associated with that exception condition is executed". This condition is in
      *>     NEITHER family GR3h item 1 names, and before PB233 it had no handling arm of any kind: the CALL
      *>     emitter filtered its enabled-name set down to EC-PROGRAM-*/EC-EXTERNAL-*, and the binder never
      *>     even queried the name, so >>TURN EC-FUNCTION-NOT-FOUND CHECKING ON wrapped nothing.
       >>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
       >>TURN EC-FUNCTION-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB233ABSENTFN IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
       END FUNCTION PB233ABSENTFN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB233PARTITION.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB233ABSENTFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC 9(4) VALUE 5.
       01 W-R PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-PROG SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
       H-PROG-P.
           DISPLAY "DECL-PROG".
           RESUME AT NEXT STATEMENT.
       H-FUNC SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-NOT-FOUND.
       H-FUNC-P.
           DISPLAY "DECL-FUNC".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> A - NOT ON EXCEPTION only, activation fails: the declarative runs, A-NOT does not.
           CALL "PB233NOSUCH"
               NOT ON EXCEPTION DISPLAY "A-NOT"
           END-CALL.
           DISPLAY "A-AFTER".
      *> B - ON EXCEPTION present: imperative-statement-1 runs and the declarative stands down.
           CALL "PB233NOSUCH"
               ON EXCEPTION DISPLAY "B-ON"
               NOT ON EXCEPTION DISPLAY "B-NOT"
           END-CALL.
           DISPLAY "B-AFTER".
      *> C - a successful call: the ON phrase is ignored (GR3i) and imperative-statement-2 runs.
           CALL "PB233OK"
               ON EXCEPTION DISPLAY "C-ON"
               NOT ON EXCEPTION DISPLAY "C-NOT"
           END-CALL.
           DISPLAY "C-AFTER".
      *> D - a user-function locate miss reaches ITS declarative (8.4.3.2.4 GR6f).
           MOVE FUNCTION PB233ABSENTFN(W-X) TO W-R.
           DISPLAY "D-AFTER".
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB233OK.
       PROCEDURE DIVISION.
       OK-P.
           DISPLAY "C-CALLEE".
           GOBACK.
       END PROGRAM PB233OK.
       END PROGRAM PB233PARTITION.
*>--- test
*> id: pb3544_item8_not_on_a_sort_transfer
*> rules: [GR-14.6.13.1.3-2, GR-14.6.13.1.3-8, GR-14.9.40.4-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3544 - a fatal status on a SORT's USING file runs no item 8 ROLLBACK:
      *>   cite.py: OK 14.6.13.1.3 2) "If the executed statement is a MERGE or SORT statement, then
      *>   the rules for those statements apply." Item 2 comes before item 8, so item 8 is not
      *>   reached.
      *>   cite.py: OK 14.9.40.4 12) b) "If a fatal exception condition exists for file-name-1, the
      *>   SORT is terminated".
      *> RELM, a RELATIVE file the APPLY COMMIT clause names, does not exist, so the SORT's implicit
      *> OPEN answers '35' (fatal) into its FILE STATUS item FM, and the SORT ends. Nothing is rolled
      *> back. Expected: WS-COUNT keeps the 0002 the second ADD made, FM holds '35', and record 2,
      *> written to RELF after the COMMIT, is still in the file. The defect rolled back under the
      *> SORT (0001, FM restored to spaces, record 2 absent).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3544SU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3544su.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT RELM ASSIGN TO "p3544su-missing.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FM.
           SELECT SWK ASSIGN TO "p3544su.tmp".
           SELECT OUTF ASSIGN TO "p3544su-out.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON RELF RELM WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       FD RELM.
       01 MREC PIC X(10).
       SD SWK.
       01 SREC PIC X(10).
       FD OUTF.
       01 OREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 FM PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           CLOSE RELF
           SORT SWK ON ASCENDING KEY SREC
               USING RELM GIVING OUTF
           DISPLAY "AFTER SORT COUNT=" WS-COUNT " FM=" FM
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
END PROGRAM P3544SU.
*>--- test
*> id: pb3542_item8_asked_at_the_raise
*> rules: [GR-14.6.13.1.3-3, GR-14.6.13.1.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3542 (its sibling, found on the way) - ISO 14.6.13.1.3 item 8 turns on the
      *> condition that was RAISED, not on the file's status after the declarative:
      *>   cite.py: OK 14.6.13.1.3 8) "However, if there is a fatal exception condition for a file
      *>   subject to an active APPLY COMMIT clause, then a ROLLBACK statement is executed
      *>   unconditionally."
      *>   cite.py: OK 14.6.13.1.3 3) "If the exception condition is a fatal EC-I-O exception
      *>   condition, then the rules for 9.1.13, I-O status apply, then ... the following rules
      *>   apply for all fatal exception conditions."
      *> Checking is NOT enabled. The READ of RELF while it is open OUTPUT ('47', fatal) runs the
      *> USE procedure, which CLOSEs RELF ('00') and completes normally; item 8 still applies to
      *> the fatal condition the READ raised. Expected: WS-COUNT and FS back to the 0001 and '00'
      *> the COMMIT saved, and record 2, written after the COMMIT, gone. The defect asked the file's
      *> status after the procedure, found the CLOSE's '00' and rolled nothing back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3542AR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3542ar.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION ON RELF.
       H-P.
           DISPLAY "HANDLED FS=" FS.
           CLOSE RELF.
           DISPLAY "CLOSED FS=" FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           READ RELF
           DISPLAY "AFTER READ COUNT=" WS-COUNT " FS=" FS
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
END PROGRAM P3542AR.
*>--- test
*> id: pb3542_item8_before_resume_at_procedure
*> rules: [GR-14.6.13.1.3-3, GR-14.6.13.1.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3542 - ISO 14.6.13.1.3 item 8's ROLLBACK runs AFTER the file's declarative and
      *> BEFORE the RESUME it ends in transfers control:
      *>   cite.py: OK 14.6.13.1.3 3) "If the exception condition is a fatal EC-I-O exception
      *>   condition, then the rules for 9.1.13, I-O status apply, then if the implementor has not
      *>   specified otherwise, the following rules apply for all fatal exception conditions."
      *>   cite.py: OK 14.6.13.1.3 8) "However, if there is a fatal exception condition for a file
      *>   subject to an active APPLY COMMIT clause, then a ROLLBACK statement is executed
      *>   unconditionally."
      *>   cite.py: OK 14.9.33.3 1) "The RESUME statement may be specified only in a declarative or
      *>   in an imperative statement in a WHEN phrase of an exception-checking PERFORM statement."
      *> Checking is NOT enabled, so the READ of RELF while it is open OUTPUT ('47', fatal) runs the
      *> USE procedure (9.1.13) and then item 8's ROLLBACK, whatever the procedure ends in. Expected:
      *> the procedure sees '47'; at P2, WS-COUNT and FS are back to the 0001 and '00' the COMMIT
      *> saved (14.9.36.4 GR3: "It also includes the file status data items"), and record 2, written
      *> after the COMMIT, is gone. The defect let RESUME AT P2 jump past the ROLLBACK (0002, '47',
      *> record 2 present).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3542RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3542ra.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION ON RELF.
       H-P.
           DISPLAY "HANDLED FS=" FS.
           RESUME AT P2.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           READ RELF
           DISPLAY "NOT REACHED".
       P2.
           DISPLAY "AT P2 COUNT=" WS-COUNT " FS=" FS
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
END PROGRAM P3542RA.
*>--- test
*> id: pb3543_item8_not_after_a_when_phrase
*> rules: [GR-14.6.13.1.3-4, GR-14.6.13.1.3-8, GR-14.9.28.4-14]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3543 - a WHEN phrase of an exception-checking PERFORM that ends in RESUME runs no
      *> item 8 ROLLBACK:
      *>   cite.py: OK 14.6.13.1.3 4) "If the executed statement is within imperative-statement-1 of
      *>   a PERFORM statement that contains a WHEN phrase that specifies the exception-name ...
      *>   the imperative statement in the WHEN phrase is executed", and NOTE 1: "The user is able
      *>   to continue by using a RESUME statement".
      *>   cite.py: OK 14.9.28.4 14) "If checking for exception-name-1 or exception-name-2 is not
      *>   enabled for imperative-statement-1 by a TURN directive, an implicit TURN directive for
      *>   exception-name-1 or exception-name-2 is assumed before the first statement in
      *>   imperative-statement-1."
      *>   cite.py: OK 14.6.13.1.3 8) "If checking for the exception condition is not enabled ..."
      *> The WHEN names EC-I-O-LOGIC-ERROR, so checking for it is enabled in the body and item 4
      *> processes the '47' of the READ of RELF while it is open OUTPUT; item 8 is not reached.
      *> Expected: WS-COUNT keeps 0002, FS keeps '47', record 2 is still in the file. The defect
      *> rolled back after the RESUME (0001, '00', record 2 absent).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3543WN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3543wn.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           PERFORM
               READ RELF
               DISPLAY "IN-BODY COUNT=" WS-COUNT " FS=" FS
           WHEN EC-I-O-LOGIC-ERROR
               DISPLAY "WHEN FS=" FS
               RESUME AT NEXT STATEMENT
           END-PERFORM
           DISPLAY "AFTER PERFORM COUNT=" WS-COUNT " FS=" FS
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
END PROGRAM P3543WN.
*>--- test
*> id: f3_perform_handler_turn_off_all
*> rules: [GR-14.6.13.1.3-4, GR-14.9.28.4-14]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.28.4 GR14 (Format 3 PERFORM): "An implicit PUSH ALL followed by TURN OFF ALL is assumed at
      *> the END of imperative-statement-1. Immediately preceding the END PERFORM phrase, there is an implicit
      *> POP ALL …". imp-2/3/4 (WHEN / OTHER / COMMON) and imp-5 (FINALLY) all execute BETWEEN those two
      *> points, so NO exception checking is in effect inside them — and §2023:14.6.13.1.1: "if checking for an
      *> exception that occurs is not enabled, no exception condition is raised".
      *>
      *> The pre-PERFORM >>TURN EC-BOUND-SUBSCRIPT CHECKING ON is what makes the rule observable. imp-1 raises
      *> the NONFATAL EC-USER-DEMO so the WHEN selects and control resumes in place (GR20). The handler then
      *> performs an out-of-range subscript, WS-E (7) on a 5-occurrence table — which GR14 says cannot raise,
      *> because checking is off inside the handler (§2023:8.4.2.3.4 GR2: a subscript beyond the highest permissible
      *> occurrence number is EC-BOUND-SUBSCRIPT, cite.py OK). It therefore takes the unchecked subscript
      *> path — a read of the compiler's scratch slot, the documented checking-off outcome for this condition —
      *> and the handler runs to completion. The FINALLY body repeats it, proving imp-5 is covered too.
      *> (The observation was an out-of-range REFERENCE MODIFICATION until kb/Work PB1707: an unchecked
      *> out-of-range reference modification now ends the run unit, so it can no longer show "checking is off".)
      *>
      *> Before the fix the handler bodies bound against the BASE TurnState — the binder cited GR21, which
      *> governs only whether an exception raised in imp-2..5 transfers control back INTO them, not whether
      *> checking is enabled there. The pre-PERFORM directive leaked in, the handler's subscript raised the
      *> FATAL EC-BOUND-SUBSCRIPT, and §2023:14.6.13.1.3 #5 terminated the run unit abnormally with no output at all.
      >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F3TOFFALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC X OCCURS 5 TIMES.
       01 WS-Z PIC X(2) VALUE "??".
       01 WS-F PIC X(2) VALUE "??".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "HELLO" TO WS-T.
           PERFORM
               RAISE EXCEPTION EC-USER-DEMO
           WHEN EC-USER-DEMO
               MOVE WS-E (7) TO WS-Z
               DISPLAY "HANDLER-DONE"
           FINALLY
               MOVE WS-E (7) TO WS-F
               DISPLAY "FINALLY-DONE"
           END-PERFORM.
           DISPLAY "AFTER".
           GOBACK.
END PROGRAM F3TOFFALL.
*>--- test
*> id: ec_data_not_finite
*> rules: [GR-14.6.13.1.3-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> EC-DATA-NOT-FINITE (ISO §2023:14.6.13.2 GR3, spec :24571; Table 13 Fatal): a standard-float SENDING operand
      *> whose content is NaN or ±Infinity is referenced. Raised at BOTH float read chokepoints — the numeric-value
      *> read (relation/arithmetic) and the string-image read (DISPLAY, or a
      *> different-usage float MOVE source). The four exemptions do NOT raise: class condition, sign condition, a
      *> ⛔ THE STRING AND MOVE-TO-ALPHANUMERIC ARMS ARE RUN-TIME CHOKEPOINTS THAT NO CONFORMING PROGRAM CAN
      *> REACH WITH A FLOAT, and this file used to assert one of them over ILLEGAL SOURCE (kb/Work PB664,
      *> 2026-09-22). `STRING WS-INF DELIMITED BY SIZE INTO WS-TXT` is refused twice over: 14.9.43.3 SR1 -
      *> "all identifiers, except identifier-4, shall be described implicitly or explicitly as usage display
      *> or national" - and SR8 - "Where identifier-1 or identifier-2 is an elementary numeric data item, it
      *> shall be described as an integer". `MOVE WS-INF TO WS-TXT` is refused by 14.9.25.3 SR10 / Table 16
      *> ("a noninteger numeric sending operand does not move to an ... alphanumeric receiver"). The leg was
      *> green only while SR1 was unenforced at the sending position; it is REMOVED rather than re-spelled,
      *> because the DISPLAY leg below reaches the same string-image read from source the standard admits.
      *> same-usage MOVE (FLOAT-BINARY-64 -> FLOAT-BINARY-64), and VALIDATE (not yet emitted). Under >>TURN … CHECKING ON the USE
      *> declarative reports the condition via FUNCTION EXCEPTION-STATUS (§2023:15.33) and RESUME AT NEXT STATEMENT
      *> (§2023:14.9.33) continues, so every leg is observable in one run. With checking OFF nothing raises.
      >>TURN EC-DATA-NOT-FINITE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-DNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-INF USAGE FLOAT-BINARY-64.
       01 WS-B   USAGE FLOAT-BINARY-64.
       01 WS-S   USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE WS-INF = 1.0E300 * 1.0E300.
           IF WS-INF IS POSITIVE CONTINUE END-IF.
           DISPLAY "SIGN-EXEMPT-OK".
           IF WS-INF IS NUMERIC CONTINUE END-IF.
           DISPLAY "CLASS-EXEMPT-OK".
           MOVE WS-INF TO WS-B.
           DISPLAY "SAME-USAGE-EXEMPT-OK".
           DISPLAY "R1".
           DISPLAY WS-INF.
           DISPLAY "R2".
           IF WS-INF > 1.0 CONTINUE END-IF.
           DISPLAY "R3".
           MOVE WS-INF TO WS-S.
           DISPLAY "DONE".
           GOBACK.
END PROGRAM EC-DNF.
*>--- test
*> id: pb3543_item8_not_with_checking_enabled
*> rules: [GR-14.6.13.1.3-5, GR-14.6.13.1.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3543 - ISO 14.6.13.1.3 item 8's ROLLBACK is the CHECKING-NOT-ENABLED arm:
      *>   cite.py: OK 14.6.13.1.3 8) "If checking for the exception condition is not enabled, the
      *>   implementor defines whether or not execution will continue ... However, if there is a
      *>   fatal exception condition for a file subject to an active APPLY COMMIT clause, then a
      *>   ROLLBACK statement is executed unconditionally."
      *>   cite.py: OK 14.6.13.1.3 5) "If checking for the exception condition is enabled and there
      *>   is an applicable USE statement ... the associated declarative is executed", and NOTE 2:
      *>   "The user is able to continue by using a RESUME statement".
      *> EC-I-O checking is ON, so the READ of RELF while it is open OUTPUT ('47', EC-I-O-LOGIC-ERROR,
      *> fatal) is item 5's: the declarative runs and RESUME AT NEXT STATEMENT continues. Item 8 is
      *> not reached, so NOTHING is rolled back. Expected: WS-COUNT keeps the 0002 the second ADD
      *> made, FS keeps '47', and record 2, written after the COMMIT, is still in the file. The
      *> defect rolled back here (0001, '00', record 2 absent).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3543CE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3543ce.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION ON RELF.
       H-P.
           DISPLAY "HANDLED FS=" FS " " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           READ RELF
           DISPLAY "AFTER READ COUNT=" WS-COUNT " FS=" FS
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
END PROGRAM P3543CE.
