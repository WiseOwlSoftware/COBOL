*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: wave_h_facilities_inert
*> rules: [GR-14.9.7.4-1, GR-14.9.36.4-1, FMT-14.9.36.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> Wave H — facility statements that change nothing the program can see here. With no APPLY COMMIT clause
      *> active COMMIT and ROLLBACK each have "the same effect as a CONTINUE statement" (§2023:14.9.7.4 GR1,
      *> §2023:14.9.36.4 GR1); VALIDATE of an alphanumeric item has no stage to take part in (PICTURE X accepts any content,
      *> §2023:14.9.50.4 GR6a and no exception checking is on, so it changes nothing (GR5); the messaging statements
      *> are the 2023 facility (kb/Work PB4744). The surrounding statements execute normally.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WAVEHINERT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-TAG   USAGE MESSAGE-TAG.
       01 MSG-BODY  PIC X(8)  VALUE "BODY".
       01 MSG-LEN   PIC 9(4)  VALUE 0.
       01 COUNTER   PIC 9     VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "START".
           COMMIT.
           ROLLBACK.
           VALIDATE MSG-BODY.
           RECEIVE FROM MSG-TAG GIVING MSG-BODY MSG-LEN
           END-RECEIVE.
           SEND TO MSG-SERVER FROM MSG-BODY RETURNING MSG-TAG
           END-SEND.
      *> the facilities are inert, so ordinary control flow around them is unaffected
           PERFORM 3 TIMES
               ADD 1 TO COUNTER
           END-PERFORM.
           DISPLAY "COUNT=" COUNTER.
           DISPLAY "END".
           GOBACK.
END PROGRAM WAVEHINERT.
*>--- test
*> id: pb137_commit_inert
*> rules: [GR-14.9.7.4-1, GR-14.9.36.4-1, GR-14.9.36.4-7, FMT-14.9.7.2, FMT-14.9.36.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB137 - the COMMIT/ROLLBACK identity. The two words leave the user-word space at the
      *> editions where 8.9 reserves them (ONE cobolWord predicate), so no operand list absorbs a
      *> following bare facility verb: `DISPLAY "OK" COMMIT` inside IF, a bare ROLLBACK, and COMMIT as
      *> the first statement of an EVALUATE WHEN arm - the position CONFORMANCE.md documented as the
      *> warning's dead spot - all parse as statements and execute as CONTINUE: the program writes no
      *> APPLY COMMIT clause, and 14.9.7.4 GR1 / 14.9.36.4 GR1 say "If this statement is executed when
      *> there is no active APPLY COMMIT clause, then it has the same effect as a CONTINUE statement with
      *> no additional phrases" (kb/Work PB3338 provides the facility; the 4.2.6 warning COBOL1579 the
      *> statements drew while it was declined is retired). Derived: OK then DONE, nothing else.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF X = 1
               DISPLAY "OK" COMMIT
           END-IF
           ROLLBACK
           EVALUATE X
               WHEN 1 COMMIT
           END-EVALUATE
           DISPLAY "DONE"
           GOBACK.
END PROGRAM CM1.
*>--- test
*> id: pb3338_commit_rollback_under_recursive_element
*> rules: [GR-14.9.7.4-2, GR-14.9.36.4-2, GR-9.1.18.7-p2]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3338 - the recursion arm of ISO 14.9.7.4 GR2: "If this statement is attempted to be executed under the
*> control of a recursive runtime element or a file SORT or MERGE statement, then the exception condition
*> EC-FLOW-COMMIT is set to exist." ISO 14.9.36.4 GR2 states the same for ROLLBACK and EC-FLOW-ROLLBACK, and 9.1.18.7
*> the pair. The shape: PB3338RM names the RELATIVE file RELF in its APPLY COMMIT clause, so the clause is active from
*> PB3338RM's activation (12.4.6.3.4 GR5), and writes record 1. It calls the RECURSIVE PB3338RR, which calls PB3338RS;
*> PB3338RS executes COMMIT and ROLLBACK while PB3338RR is active, that is, under the control of a recursive runtime
*> element. Both conditions are Fatal (14.6.13.1.6 Table 13) and enabled by the TURN directive, so the format-3
*> declarative runs and RESUME AT NEXT STATEMENT continues. Expected, from those rules:
*>   HANDLED=EC-FLOW-COMMIT     PB3338RS's COMMIT, under the recursive PB3338RR
*>   HANDLED=EC-FLOW-ROLLBACK   PB3338RS's ROLLBACK, likewise
*>   RECORD 1 ABSENT            back in PB3338RM, no recursive element is active and its ROLLBACK restores RELF to
*>                              the start of the run unit (14.9.36.4 GR3): the COMMIT under PB3338RR committed nothing.
*>                              That state had no file (OPEN OUTPUT created it), so the ROLLBACK removes it and the
*>                              OPTIONAL file's OPEN INPUT answers 05 (9.1.13.2 item 4 a)) before the READ (kb/Work PB3492).
*> Negative control: PB3338RM's own activation raises no EC-FLOW-APPLY-COMMIT, and its ROLLBACK raises nothing.
      >>TURN EC-FLOW-COMMIT EC-FLOW-ROLLBACK EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338RM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL RELF ASSIGN TO "pb3338rm.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-COMMIT EC-FLOW-ROLLBACK EC-FLOW-APPLY-COMMIT.
       H-P.
           DISPLAY "MAIN HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           CALL "PB3338RR"
           ROLLBACK
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 1 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 1 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 1=" RREC
           END-READ
           CLOSE RELF
           STOP RUN.
       END PROGRAM PB3338RM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338RR RECURSIVE.
       PROCEDURE DIVISION.
           CALL "PB3338RS"
           GOBACK.
       END PROGRAM PB3338RR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338RS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-COMMIT EC-FLOW-ROLLBACK.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMMIT
           ROLLBACK
           GOBACK.
       END PROGRAM PB3338RS.
*>--- test
*> id: pb3540_commit_rollback_under_method
*> rules: [GR-14.9.7.4-2, GR-14.9.36.4-2, GR-9.1.18.7-p2, SR-9.1.18.6-p1]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3540 - the recursion arm of 14.9.7.4 GR2 for a METHOD: "If this statement is attempted to be executed under
*> the control of a recursive runtime element or a file SORT or MERGE statement, then the exception condition
*> EC-FLOW-COMMIT is set to exist." 14.9.36.4 GR2 says the same of ROLLBACK and EC-FLOW-ROLLBACK, and 9.1.18.7 pairs
*> them: "EC-FLOW-COMMIT and EC-FLOW-ROLLBACK are also raised if a commit or rollback is attempted to be executed while
*> under the control of a recursive runtime element." 8.6.6 makes a method one: "Functions and methods are always
*> recursive." 9.1.18.6 puts the statements out of a method's reach altogether, "nor in any runtime elements that they
*> invoke". The shape: PB3540M names the RELATIVE file RELF in its APPLY COMMIT clause, so the clause is active from
*> PB3540M's activation (12.4.6.3.4 GR5), and writes record 1. It INVOKEs the object method DOWORK of PB3540C, which
*> CALLs PB3540S (no RECURSIVE attribute of its own); PB3540S executes COMMIT and ROLLBACK while the method is running,
*> that is, under the control of a recursive runtime element. Both conditions are Fatal (14.6.13.1.6 Table 13) and
*> enabled by the TURN directive, so the format-3 declarative runs and RESUME AT NEXT STATEMENT continues. Expected,
*> from those rules:
*>   HANDLED=EC-FLOW-COMMIT     PB3540S's COMMIT, under the method
*>   HANDLED=EC-FLOW-ROLLBACK   PB3540S's ROLLBACK, likewise
*>   RECORD 1 ABSENT            back in PB3540M no recursive element is active and its ROLLBACK restores RELF to the
*>                              start of the run unit (14.9.36.4 GR3): the COMMIT under the method committed nothing.
*>                              That state had no file (OPEN OUTPUT created it), so the ROLLBACK removes it and the
*>                              OPTIONAL file's OPEN INPUT answers 05 (9.1.13.2 item 4 a)) before the READ (kb/Work PB3492).
*> Negative control: PB3540M's own activation raises no EC-FLOW-APPLY-COMMIT, and its ROLLBACK raises nothing.
      >>TURN EC-FLOW-COMMIT EC-FLOW-ROLLBACK EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3540C.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL RELF ASSIGN TO "pb3540m.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 O USAGE OBJECT REFERENCE PB3540C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-COMMIT EC-FLOW-ROLLBACK EC-FLOW-APPLY-COMMIT.
       H-P.
           DISPLAY "MAIN HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           INVOKE PB3540C "NEW" RETURNING O
           INVOKE O "DOWORK"
           ROLLBACK
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 1 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 1 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 1=" RREC
           END-READ
           CLOSE RELF
           STOP RUN.
       END PROGRAM PB3540M.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3540C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DOWORK.
       PROCEDURE DIVISION.
       MMAIN.
           CALL "PB3540S".
       END METHOD DOWORK.
       END OBJECT.
       END CLASS PB3540C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540S.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-COMMIT EC-FLOW-ROLLBACK.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMMIT
           ROLLBACK
           GOBACK.
       END PROGRAM PB3540S.
*>--- test
*> id: pb3540_commit_under_factory_method_unchecked
*> rules: [GR-14.9.7.4-2, GR-9.1.18.7-p2]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3540 - the same recursion arm of 14.9.7.4 GR2 as pb3540_commit_rollback_under_method, reached through a
*> FACTORY method and with checking off: "If this statement is attempted to be executed under the control of a
*> recursive runtime element or a file SORT or MERGE statement, then the exception condition EC-FLOW-COMMIT is set to
*> exist." A factory method is a method, and 8.6.6 makes every method recursive ("Functions and methods are always
*> recursive."). PB3540F names the RELATIVE file RELF in its APPLY COMMIT clause and writes record 1; it INVOKEs the
*> factory method DOWORK of PB3540K, which CALLs PB3540U; PB3540U executes COMMIT while the method is running. No
*> checking is enabled anywhere, so the condition exists and nothing else happens (docs/CONFORMANCE.md A.4.3: a
*> forbidden statement with checking off is not executed): the COMMIT commits nothing. Expected:
*>   RECORD 1 ABSENT   PB3540F's own ROLLBACK, with no recursive element active, restores RELF to the start of the run
*>                     unit (14.9.36.4 GR3). Before PB3540 the COMMIT under the method went through, record 1 was
*>                     committed, and this line read RECORD 1=AAAA.
*>                     The run unit's start had no file (OPEN OUTPUT created it), so the ROLLBACK removes it and the
*>                     OPTIONAL file's OPEN INPUT answers 05 (9.1.13.2 item 4 a)) before the READ (kb/Work PB3492).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3540K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL RELF ASSIGN TO "pb3540f.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           INVOKE PB3540K "DOWORK"
           ROLLBACK
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 1 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 1 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 1=" RREC
           END-READ
           CLOSE RELF
           STOP RUN.
       END PROGRAM PB3540F.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3540K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DOWORK.
       PROCEDURE DIVISION.
       MMAIN.
           CALL "PB3540U".
       END METHOD DOWORK.
       END FACTORY.
       END CLASS PB3540K.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540U.
       PROCEDURE DIVISION.
       MAIN-P.
           COMMIT
           GOBACK.
       END PROGRAM PB3540U.
*>--- test
*> id: pb3541_deactivated_clause_releases_its_file
*> rules: [GR-14.9.7.4-3, GR-12.4.6.3.4-5, GR-14.9.36.4-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3541 - a file connector leaves commit control when the last APPLY COMMIT clause naming it is deactivated.
*> ISO 14.9.7.4 GR3: "The COMMIT statement also deactivates any APPLY COMMIT clauses in exited initial programs and
*> canceled runtime elements." ISO 12.4.6.3.4 GR5: "An APPLY COMMIT clause is active when the runtime element in which
*> it is contained has been activated and, in the case of canceled runtime elements and exited initial programs, has
*> not been deactivated by a COMMIT or ROLLBACK statement". ISO 14.9.36.4 GR3: "All files and data-items referenced in
*> active APPLY COMMIT clauses are restored to the state they were in at the execution of the last COMMIT statement".
*> PB3541M's own clause names only WS-X. PB3541S names the EXTERNAL RELATIVE file RELF in its clause; it is called,
*> canceled, and the COMMIT deactivates its clause. PB3541T describes RELF with no clause (no element then has a clause
*> in effect for the connector, ISO 12.4.6.3.4 GR2) and writes record 1 after the COMMIT. Expected, from those rules:
*> the ROLLBACK restores WS-X (an active clause names it) to the 0001 the COMMIT saved and leaves record 1, written
*> through a connector no active clause names, in the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3541M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON WS-X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9(4) VALUE 1.
       01 WS-OP PIC X.
       PROCEDURE DIVISION.
           CALL "PB3541S"
           CANCEL "PB3541S"
           COMMIT
           MOVE "W" TO WS-OP
           CALL "PB3541T" USING WS-OP
           MOVE 5 TO WS-X
           ROLLBACK
           DISPLAY "AFTER ROLLBACK WS-X=" WS-X
           MOVE "R" TO WS-OP
           CALL "PB3541T" USING WS-OP
           STOP RUN.
       END PROGRAM PB3541M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3541S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3541.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS EXTERNAL.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) IS EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "PB3541S ACTIVATED"
           GOBACK.
       END PROGRAM PB3541S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3541T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3541.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS EXTERNAL.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) IS EXTERNAL.
       LINKAGE SECTION.
       01 OP PIC X.
       PROCEDURE DIVISION USING OP.
           MOVE 1 TO RK
           IF OP = "W"
               OPEN OUTPUT RELF
               MOVE "AAAA" TO RREC
               WRITE RREC
                   INVALID KEY DISPLAY "WRITE INVALID"
               END-WRITE
               CLOSE RELF
           ELSE
               OPEN INPUT RELF
               READ RELF
                   INVALID KEY DISPLAY "RECORD 1 ABSENT"
                   NOT INVALID KEY DISPLAY "RECORD 1=" RREC
               END-READ
               CLOSE RELF
           END-IF
           GOBACK.
       END PROGRAM PB3541T.
*>--- test
*> id: pb137-commit-recursive
*> rules: [SR-14.9.7.3-1, GR-14.9.7.4-2]
*> portable: unverified
*>---
      *> ISO 14.9.7.3 SR1: COMMIT shall not be specified in a RECURSIVE source element (kb/Work PB137 -
      *> the old payload-free BoundNop made the SR unenforceable).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB137R RECURSIVE.
       PROCEDURE DIVISION.
       MAIN.
           COMMIT
           GOBACK.
       END PROGRAM PB137R.
*>--- test
*> id: pb137-rollback-in-function
*> rules: [SR-14.9.7.3-1, SR-14.9.36.3-1, GR-14.9.36.4-2]
*> portable: unverified
*>---
      *> ISO 14.9.36.3 SR1 via 8.6.6: a FUNCTION is ALWAYS recursive, so ROLLBACK inside one is the same
      *> recursive-source-element ban (kb/Work PB137).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB137F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION RETURNING L-R.
       P.
           ROLLBACK
           MOVE 1 TO L-R
           GOBACK.
       END FUNCTION PB137F.
*>--- test
*> id: pb137-commit-in-sort-proc
*> rules: [SR-14.9.7.3-2, GR-14.9.7.4-2]
*> portable: unverified
*>---
      *> ISO 14.9.7.3 SR2: COMMIT shall not be specified in the input or output procedure of a MERGE or
      *> file SORT statement - the cross-pass that implemented exactly this ban carried a MERGE-only
      *> predicate; the identity-bearing bound node makes the sibling reachable (kb/Work PB137).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB137S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SWK ASSIGN TO "pb137-sort.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SWK.
       01 SW-REC.
          05 SW-KEY PIC S9(4) COMP.
       WORKING-STORAGE SECTION.
       01 DONE-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           SORT SWK ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           STOP RUN.
       FEED.
           MOVE 1 TO SW-KEY
           RELEASE SW-REC
           COMMIT.
       DRAIN.
           PERFORM UNTIL DONE-FLAG = "Y"
               RETURN SWK RECORD
                   AT END MOVE "Y" TO DONE-FLAG
               END-RETURN
           END-PERFORM.
*>--- test
*> id: pb3540_commit_in_object_method
*> rules: [SR-9.1.18.6-p1, SR-14.9.7.3-1]
*> portable: unverified
*>---
*> kb/Work PB3540 - the static reach of ISO 9.1.18.6: "APPLY COMMIT clauses, and the COMMIT and ROLLBACK statements are
*> not permitted in factory and object classes, nor in any of their methods nor in any runtime elements that they
*> invoke." A COMMIT written in a method of an object definition is refused at translation: 14.9.7.3 SR1 reads "This
*> statement shall not be specified in a recursive source element." (8.6.6: "Functions and methods are
*> always recursive."), COBOL1690. The dynamic half, a program a method invokes, is the runtime's
*> (pb3540_commit_rollback_under_method). Refused at 2023, the one edition that has the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3540G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB3540G.
       PROCEDURE DIVISION.
           INVOKE PB3540G "NEW" RETURNING O
           INVOKE O "DOWORK"
           STOP RUN.
       END PROGRAM PB3540E.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3540G INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DOWORK.
       PROCEDURE DIVISION.
       MMAIN.
           COMMIT.
       END METHOD DOWORK.
       END OBJECT.
       END CLASS PB3540G.
