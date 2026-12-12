*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3338_apply_commit_below_2023
*> rules: [GR-12.4.6.3.4-1, FMT-12.4.6.3.2]
*> portable: unverified
*>---
*> kb/Work PB3338 - the APPLY COMMIT clause is a COBOL-2023 addition (Annex E.3.2 item 2): the I-O-CONTROL
*> paragraph of ISO/IEC 1989:2002 and 2014 has no APPLY clause, so below 2023 the clause is refused by its edition
*> (COBOL0900, kb/Work PB5025: the grammar spells it at every edition and the conformance pass names COBOL-2023).
*> Its 2023 twin, which runs, is pb3338_apply_commit_rollback.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338BE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338be.dat"
               ORGANIZATION IS RELATIVE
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
           STOP RUN.
*>--- test
*> id: pb3338_apply_commit_external_two_elements
*> rules: [GR-12.4.6.3.4-2, GR-14.9.36.4-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.4 GR2: "If the same file connector is specified in more than one runtime element within
*> the run unit, then all or none of the runtime elements shall have an associated APPLY COMMIT clause in effect for that
*> file connector and that file connector shall be an external file connector." Both programs describe the EXTERNAL
*> RELATIVE file RELF and both name it in an APPLY COMMIT clause, so one file connector is under one transaction.
*> ISO 14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state they
*> were in at the execution of the last COMMIT statement". Expected, from those rules: the first program writes record 1,
*> COMMITs, writes record 2 and calls the second, whose ROLLBACK acts on the shared connector; record 2 is gone and
*> record 1, written before the COMMIT, survives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338G2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338g2.dat"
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
       01 RK PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           CALL "PB3338G2B"
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           MOVE 1 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 1 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 1=" RREC
           END-READ
           CLOSE RELF
           STOP RUN.
       END PROGRAM PB3338G2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338G2B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338g2.dat"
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
       01 RK PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
           ROLLBACK
           GOBACK.
       END PROGRAM PB3338G2B.
*>--- test
*> id: pb3338_ec_flow_apply_commit_under_recursive_element
*> rules: [GR-12.4.6.3.4-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3338, review finding w1154a R1-2 - the COMPILED path of ISO 12.4.6.3.4 GR3: "If a runtime element that
*> contains an APPLY COMMIT clause is attempted to be activated under the control of a recursive runtime element, then
*> the EC-FLOW-APPLY exception condition is set to exist." Table 13 (14.6.13.1.6) names the condition
*> EC-FLOW-APPLY-COMMIT, Fatal; it is the ACTIVATING element's condition, decided by the CALL statement's checking
*> (docs/CONFORMANCE.md 5, A.4.3 determination (d)). The RECURSIVE PB3338RA is active throughout and CALLs PB3338RB,
*> whose clause names W:
*>   HANDLED=EC-FLOW-APPLY-COMMIT  the first CALL, checking on: the condition exists, the declarative runs, and RESUME
*>                                 AT NEXT STATEMENT continues after the CALL; the activation was only attempted, so
*>                                 PB3338RB does not run.
*>   B W=Z                         the second CALL, checking off at that CALL: no condition, and the clause stays
*>                                 inactive (determination (d)), so PB3338RB's ROLLBACK has no active clause and is a
*>                                 CONTINUE (14.9.36.4 GR1).
*>   END
      >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338RA RECURSIVE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-PARA.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           CALL "PB3338RB"
      >>TURN EC-FLOW-APPLY-COMMIT CHECKING OFF
           CALL "PB3338RB"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PB3338RA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338RB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       PROCEDURE DIVISION.
           MOVE "Z" TO W
           ROLLBACK
           DISPLAY "B W=" W
           MOVE "I" TO W
           GOBACK.
       END PROGRAM PB3338RB.
*>--- test
*> id: pb3540_commit_under_method_below_2023
*> rules: [GR-12.4.6.3.4-3]
*> portable: unverified
*>---
*> kb/Work PB3540 - the APPLY COMMIT clause, COMMIT and ROLLBACK are COBOL-2023 additions (Annex E.3.2 item 2), so the
*> program of its 2023 twin pb3540_commit_rollback_under_method, which carries the clause in the program that INVOKEs
*> a method, is refused below 2023 at the clause by its edition (COBOL0900, kb/Work PB5025).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3540Z.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3540n.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 O USAGE OBJECT REFERENCE PB3540Z.
       PROCEDURE DIVISION.
           INVOKE PB3540Z "NEW" RETURNING O
           INVOKE O "DOWORK"
           STOP RUN.
       END PROGRAM PB3540N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3540Z INHERITS FROM BASE.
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
           DISPLAY "DOWORK".
       END METHOD DOWORK.
       END OBJECT.
       END CLASS PB3540Z.
*>--- test
*> id: pb3540_ec_flow_apply_commit_under_method
*> rules: [GR-12.4.6.3.4-3, GR-9.1.18.7-p1, SR-9.1.18.6-p1]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3540 - the activation arm of 12.4.6.3.4 GR3 for a METHOD: "If a runtime element that contains an APPLY
*> COMMIT clause is attempted to be activated under the control of a recursive runtime element, then the EC-FLOW-APPLY
*> exception condition is set to exist." 9.1.18.7 words it as "an APPLY COMMIT clause is attempted to be activated in a
*> runtime element that is invoked by a recursive runtime element", and 8.6.6 makes a method one: "Functions and
*> methods are always recursive." Table 13 (14.6.13.1.6) names the condition EC-FLOW-APPLY-COMMIT, Fatal; it is the
*> ACTIVATING element's condition, decided by the CALL statement's checking (docs/CONFORMANCE.md 5, A.4.3
*> determination (d)). The method DOWORK of PB3540A is running throughout and CALLs PB3540B, whose clause names W,
*> once with checking on at the CALL and once with checking off. Expected:
*>   HANDLED=EC-FLOW-APPLY-COMMIT  the first CALL, checking on: the condition exists, the declarative runs, and
*>                                 RESUME AT NEXT STATEMENT continues after the CALL; the activation was only
*>                                 attempted, so PB3540B does not run.
*>   B W=Z                         the second CALL, checking off at that CALL: no condition, and the clause stays
*>                                 inactive (determination (d)), so PB3540B's ROLLBACK has no active clause and is a
*>                                 CONTINUE (14.9.36.4 GR1).
*>   END
      >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3540A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB3540A.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB3540A "NEW" RETURNING O
           INVOKE O "DOWORK"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PB3540M.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3540A INHERITS FROM BASE.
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
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-PARA.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MMAIN SECTION.
       MMAIN-P.
           CALL "PB3540B"
      >>TURN EC-FLOW-APPLY-COMMIT CHECKING OFF
           CALL "PB3540B".
       END METHOD DOWORK.
       END OBJECT.
       END CLASS PB3540A.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       PROCEDURE DIVISION.
           MOVE "Z" TO W
           ROLLBACK
           DISPLAY "B W=" W
           MOVE "I" TO W
           GOBACK.
       END PROGRAM PB3540B.
*>--- test
*> id: pb3338_ec_flow_apply_commit_under_sort
*> rules: [GR-12.4.6.3.4-4, GR-12.4.6.3.4-5]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3338, review finding w1154a R1-2 - the COMPILED path of ISO 12.4.6.3.4 GR4: "If a runtime element that
*> contains an APPLY COMMIT clause is attempted to be invoked under the control of a file sort or a merge, then the
*> EC-FLOW-APPLY exception condition is set to exist." Table 13 (14.6.13.1.6) names the condition EC-FLOW-APPLY-COMMIT:
*> "Invocation of a runtime element with an APPLY COMMIT clause in effect by a runtime element for which commit and
*> rollback is not permitted", Fatal. It is the ACTIVATING element's condition, so the CALL statement's checking decides
*> it (docs/CONFORMANCE.md 5, A.4.3 determination (d)); the run unit latches it at the CALL, before the activated
*> element's own checking scope opens. PB3338SA's SORT input procedure CALLs PB3338SB, whose clause names W:
*>   B W=Z                         the first CALL, checking off at that CALL: no condition, and the clause stays
*>                                 inactive (determination (d)), so PB3338SB's ROLLBACK has no active clause and is a
*>                                 CONTINUE (14.9.36.4 GR1): W keeps the Z PB3338SB moved into it.
*>   B W=Z                         the second, from PB3338SC (activated by a CALL with checking on), whose own CALL
*>                                 statement has checking off: the latch is the activating CALL's, not PB3338SA's, so
*>                                 again no condition and an inactive clause.
*>   HANDLED=EC-FLOW-APPLY-COMMIT  the third CALL, checking on: the condition exists and the declarative runs; the
*>                                 activation was only attempted, so PB3338SB does not run. The declarative ends in
*>                                 RESUME, so it does not complete normally (14.6.13.1.2), and 14.9.40.4 GR17 "If a USE
*>                                 procedure invoked while a format 1 SORT statement is active does not complete
*>                                 normally, the SORT statement is terminated": control leaves the SORT.
*>   AFTER SORT
*>   B W=I                         the fourth CALL, after the SORT: the clause is activated (GR5), saving W = I, so the
*>                                 ROLLBACK restores it (14.9.36.4 GR3): the positive control.
      >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3338SW".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-PARA.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IP
               OUTPUT PROCEDURE OP
           DISPLAY "AFTER SORT"
           CALL "PB3338SB"
           STOP RUN.
       IP SECTION.
       IP-1.
      >>TURN EC-FLOW-APPLY-COMMIT CHECKING OFF
           CALL "PB3338SB"
      >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
           CALL "PB3338SC"
           CALL "PB3338SB"
           MOVE "AAAA" TO SR
           RELEASE SR.
       OP SECTION.
       OP-1.
           RETURN SF AT END CONTINUE END-RETURN.
       END PROGRAM PB3338SA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       PROCEDURE DIVISION.
           MOVE "Z" TO W
           ROLLBACK
           DISPLAY "B W=" W
           MOVE "I" TO W
           GOBACK.
       END PROGRAM PB3338SB.
      >>TURN EC-FLOW-APPLY-COMMIT CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SC.
       PROCEDURE DIVISION.
           CALL "PB3338SB"
           GOBACK.
       END PROGRAM PB3338SC.
*>--- test
*> id: pb3338_apply_commit_gr6_set_address
*> rules: [GR-12.4.6.3.4-6]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.4 GR6: "If an attempt is made to change the address of a data item containing a
*> data-item subject to an APPLY COMMIT clause, the EC-FLOW-APPLY-COMMIT exception condition is set to exist. The
*> ability to detect this is processor dependent." The determination (docs/CONFORMANCE.md section 5, A.4.3): no
*> statement can make that attempt. The SET statement's address form requires a BASED item, ISO 14.9.39.3 SR18:
*> "Data-name-1 shall be a based data item." (COBOL0869), and ISO 12.4.6.3.3 SR10 keeps a BASED item out of the
*> clause, so an item the clause names can never be rebased. The shape: a LINKAGE item named in the clause, rebased
*> by SET ADDRESS OF. Fails if the SET compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338G6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON LK-ITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC X(4) VALUE "BBBB".
       LINKAGE SECTION.
       01 LK-ITEM PIC X(4).
       PROCEDURE DIVISION USING LK-ITEM.
           SET ADDRESS OF LK-ITEM TO ADDRESS OF WS-B
           DISPLAY "UNREACHABLE"
           GOBACK.
*>--- test
*> id: pb3338_apply_commit_sr1_file_of_another_element
*> rules: [SR-12.4.6.3.3-1]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR1: "File-name-1 shall be specified in the FILE-CONTROL paragraph of the source
*> element that contains this clause."
*> The shape: a contained program's APPLY COMMIT clause names RELF, a file of its CONTAINING program's FILE-CONTROL
*> paragraph (not GLOBAL, so not visible to the contained program at all). The clause names a file this element's
*> FILE-CONTROL paragraph does not specify, so it is refused under SR1, COBOL4709 (kb/Work PB3557: it used to draw
*> COBOL1639, an undefined data-name, and the descriptor's SR1 report had no code path). Fails if the clause is accepted
*> or refused otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB3338S1I"
           DISPLAY "UNREACHABLE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S1I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3338S1I.
       END PROGRAM PB3338S1.
*>--- test
*> id: pb3338_apply_commit_sr10_based_item
*> rules: [SR-12.4.6.3.3-10]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR10: "No data items referenced by the FILE STATUS clause, the LINAGE clause, the RECORD clause, or separately specified in the APPLY COMMIT clause shall be subject to a BASED clause."
*> The shape: identifier-1 is a BASED item. The clause is accepted for a RELATIVE file, so the only refusal this program can
*> draw is SR10's own, by name (COBOL4709). Fails if the clause is accepted or refused for another reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338sa.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-B.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-B PIC X(10) BASED.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb3338_apply_commit_sr11_global_file
*> rules: [SR-12.4.6.3.3-11]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR11: "Where a file or record area is declared with the GLOBAL clause, it may only be
*> specified in the APPLY COMMIT clause of the same source element."
*> The shape: a contained program's APPLY COMMIT clause names RELF, a file its CONTAINING program declares with the
*> GLOBAL clause (FD RELF IS GLOBAL). The name is visible in the contained program, and SR11 still keeps it out of that
*> program's clause (as SR1 does: RELF is not in the contained program's FILE-CONTROL paragraph). The name IS visible in
*> the contained program (ISO 13.18.27.4 GR1: the file-name of a GLOBAL FD is a global name), so it is refused under its
*> own rule, COBOL4709, never as an undefined data-name (kb/Work PB3557: COBOL1639 said "no declaration in this source
*> element gives the name", false for a visible GLOBAL file). Fails if the clause is accepted or refused otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338sb.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS GLOBAL.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB3338SBI"
           DISPLAY "UNREACHABLE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SBI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3338SBI.
       END PROGRAM PB3338SB.
*>--- test
*> id: pb3557_apply_commit_sr11_global_record_area
*> rules: [SR-12.4.6.3.3-11]
*> portable: unverified
*>---
*> kb/Work PB3557 - ISO 12.4.6.3.3 SR11: "Where a file or record area is declared with the GLOBAL clause, it may only be
*> specified in the APPLY COMMIT clause of the same source element."
*> The shape: a contained program's APPLY COMMIT clause names RREC, the record area of RELF, a file its CONTAINING program
*> declares with the GLOBAL clause (the record-names of a GLOBAL FD are global names, ISO 13.18.27.4 GR1). SR11's second
*> noun is the record area, so the clause is refused under SR11 (COBOL4709) - not as an undefined data-name, for the name
*> IS declared and visible to the contained program. Fails if the clause is accepted or refused otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3557RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3557ra.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS GLOBAL.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB3557RAI"
           DISPLAY "UNREACHABLE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3557RAI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON RREC.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3557RAI.
       END PROGRAM PB3557RA.
*>--- test
*> id: pb3557_apply_commit_sr11_qualified_global_record_area
*> rules: [SR-12.4.6.3.3-11]
*> portable: unverified
*>---
*> kb/Work PB3557 (review R1-1) - ISO 12.4.6.3.3 SR11: "Where a file or record area is declared with the GLOBAL clause,
*> it may only be specified in the APPLY COMMIT clause of the same source element."
*> The shape: a contained program's APPLY COMMIT clause names RREC IN RELF, the record area of RELF written with its
*> file-report-qualifier (ISO 8.4.2.2.2 Format 1: "data-name-1 [ data-qualifier ] ... [ file-report-qualifier ]"),
*> where RELF is a file its CONTAINING program declares with the GLOBAL clause. The qualified spelling names the same
*> GLOBAL record area as the bare word, so the clause is refused under SR11 (COBOL4709) - not as an undefined data-name.
*> Fails if the clause is accepted or refused otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3557QA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3557qa.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS GLOBAL.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB3557QAI"
           DISPLAY "UNREACHABLE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3557QAI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON RREC IN RELF.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3557QAI.
       END PROGRAM PB3557QA.
