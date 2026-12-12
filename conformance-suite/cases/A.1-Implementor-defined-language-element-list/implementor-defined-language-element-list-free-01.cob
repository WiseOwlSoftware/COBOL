*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1541_permanent_error_remains_in_effect
*> rules: [DOC-A.1-105]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:9.1.13.1 (Permanent error condition) and Annex A.1 item 105 (DOC-A.1-105, technique CLOSE).
      *> §2023:9.1.13.1: "Permanent error. The input-output statement was unsuccessfully executed as the result of an
      *> error that precluded further processing of the file. ... The permanent error condition remains in effect
      *> for all subsequent input-output operations on the file unless an implementor-defined technique is invoked
      *> to correct the permanent error condition." The technique this processor provides (Annex A.1 item 105, an
      *> optional item documented in docs/CONFORMANCE.md DOC-A.1-105) is CLOSE: a completed CLOSE ends the
      *> condition, so the next OPEN starts clean. Every other statement on the connector is unsuccessful, touches
      *> nothing, and sets the SAME I-O status again.
      *> The error is produced by §2023:14.9.51.4 GR29b: "If the relative key data item contains a value that is less
      *> than 1 ..., the execution of the WRITE statement is unsuccessful, and the I-O status for the write file
      *> connector is set to '34'" - a '3x' value, i.e. a permanent error (§2023:9.1.13.6).
      *>
      *> WHY EACH LEG CAN FAIL: every statement below is one that would SUCCEED on a healthy connector - the WRITE
      *> of record 2 ('00' + a record), the READ of record 1 ('00'), the REWRITE and DELETE of the record just read,
      *> the START, the UNLOCK, the OPEN's own already-open answer would be '41' - so each '34' is the condition
      *> being in effect and nothing else. The reopened reads then prove that NOTHING was done while it was in
      *> effect: record 1 still holds "A" (the stuck REWRITE and DELETE changed nothing) and record 2 does not exist
      *> (the stuck WRITE stored nothing). The CLOSE answering '00' and the OPEN I-O + WRITE of record 3 answering
      *> '00' prove the technique ends it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1541PE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1541pe.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X.
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE 1 TO RK.
           MOVE "A" TO R.
           WRITE R.
           DISPLAY "WRITE1 " FS.
           CLOSE F.
           OPEN I-O F.
           DISPLAY "OPEN " FS.
      *> The permanent error.
           MOVE 0 TO RK.
           MOVE "B" TO R.
           WRITE R.
           DISPLAY "WRITE0 " FS.
      *> Everything after it, each a statement that would succeed on a healthy connector.
           MOVE 2 TO RK.
           MOVE "C" TO R.
           WRITE R.
           DISPLAY "WRITE2 " FS.
           MOVE 1 TO RK.
           READ F.
           DISPLAY "READ " FS.
           READ F NEXT.
           DISPLAY "READNEXT " FS.
           REWRITE R.
           DISPLAY "REWRITE " FS.
           DELETE F.
           DISPLAY "DELETE " FS.
           START F KEY IS EQUAL TO RK.
           DISPLAY "START " FS.
           UNLOCK F.
           DISPLAY "UNLOCK " FS.
           OPEN I-O F.
           DISPLAY "REOPEN " FS.
      *> The correction technique.
           CLOSE F.
           DISPLAY "CLOSE " FS.
           OPEN INPUT F.
           DISPLAY "OPENIN " FS.
           MOVE 1 TO RK.
           READ F.
           DISPLAY "READ1 " FS " " R.
           MOVE 2 TO RK.
           READ F.
           DISPLAY "READ2 " FS.
           CLOSE F.
           OPEN I-O F.
           MOVE 3 TO RK.
           MOVE "D" TO R.
           WRITE R.
           DISPLAY "WRITE3 " FS.
           CLOSE F.
           DISPLAY "CLOSE " FS.
           GOBACK.
END PROGRAM PB1541PE.
*>--- test
*> id: oo_property_ref
*> rules: [DOC-A.1-121]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOPRF1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CACC7
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE CACC7.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CACC7 "NEW" RETURNING A.
           DISPLAY BAL OF A.
           MOVE 555 TO BAL OF A.
           DISPLAY BAL OF A.
           ADD 20 TO BAL OF A.
           DISPLAY BAL OF A.
           GOBACK.
       END PROGRAM OOPRF1.

       IDENTIFICATION DIVISION.
       CLASS-ID. CACC7 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CACC7.
*>--- test
*> id: pb1520_property_keyword_spelled_name
*> rules: [DOC-A.1-121]
*> accept: [2002]
*> portable: unverified
*>---
      *> Annex A.1 item 121 (docs/CONFORMANCE.md DOC-A.1-121, ISO 11.7.4 GR1 a): "If the PROPERTY clause is
      *> specified, the name is implementor-defined"): WiseOwl COBOL names the accessors __GET_<P> and __SET_<P>
      *> for EVERY legal property-name, one spelled like a .NET keyword included -- GET PROPERTY long is __GET_LONG,
      *> never an altered or escaped spelling.  The earlier PARTIAL verdict rested on a probe in which the generated
      *> C# held `long __GET_@LONG()` and Roslyn refused it (CS1002); this golden is the committed witness that
      *> the name now composes once, from the whole word, and that the program runs.  kb/Work PB1520.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES -- NOT FROM A RUN:
      *> ISO 8.4.3.9.1: "A get property method is a method explicitly defined with the GET PROPERTY phrase or a
      *> method implicitly generated for a data item described with the PROPERTY clause; a set property method is
      *> a method explicitly defined with the SET PROPERTY phrase or ..." and a property reference gets through the
      *> get method and puts through the set method.
      *> 1. DISPLAY LONG OF A gets through the explicit GET PROPERTY LONG method, which returns W-LONG (7):  00007
      *> 2. MOVE 555 TO LONG OF A puts through the explicit SET PROPERTY LONG method (W-LONG := 555):          00555
      *> 3. DISPLAY INT OF A gets through the implicit accessor of the data item INT (VALUE 100):         00100
      *> 4. ADD 20 TO INT OF A reads then puts through the implicit accessors:                                00120
      *> 5. DISPLAY 2ND-VAL OF A gets through the implicit accessor of a property-name that STARTS WITH A DIGIT (a legal user-defined
      *>    word needs only one letter, 8.3.2.2 3); the accessor is __GET_2ND_VAL, the whole upper-cased word written as a .NET identifier,
      *>    never __GET__2ND_VAL with a guard underscore the prefix makes useless; DOC-A.1-121):                                  00030
      *> 6. ADD 5 TO 2ND-VAL OF A reads then puts through the implicit accessors:                                                  00035
      *> DISCRIMINATOR: a compiler that spells the accessor with the keyword escaped (__GET_@LONG) or that fails to
      *> translate the generated class prints nothing at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1520P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1520C
           PROPERTY LONG
           PROPERTY INT
           PROPERTY 2ND-VAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1520C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1520C "NEW" RETURNING A.
           DISPLAY LONG OF A.
           MOVE 555 TO LONG OF A.
           DISPLAY LONG OF A.
           DISPLAY INT OF A.
           ADD 20 TO INT OF A.
           DISPLAY INT OF A.
           DISPLAY 2ND-VAL OF A.
           ADD 5 TO 2ND-VAL OF A.
           DISPLAY 2ND-VAL OF A.
           GOBACK.
       END PROGRAM PB1520P.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1520C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-LONG PIC 9(5) VALUE 7.
       01 INT PIC 9(5) VALUE 100 PROPERTY.
       01 2ND-VAL PIC 9(5) VALUE 30 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY LONG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-LONG TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY LONG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           MOVE LK-V TO W-LONG.
       END METHOD.
       END OBJECT.
       END CLASS PB1520C.
*>--- test
*> id: w59h_non_cobol_names_not_found
*> rules: [DOC-A.1-13, DOC-A.1-15, DOC-A.1-142, DOC-A.1-143, DOC-A.1-217]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1536 Q1 / R43 item 3 - Annex A.1 items 13, 15 and 142
      *> (and the optional item 143) are CONDITIONALLY REQUIRED on support for
      *> non-COBOL programs, and WiseOwl COBOL provides none (item 88, the
      *> function twin, is w59h_non_cobol_function_not_found from 2014):
      *> docs/CONFORMANCE.md section 7 records each as "Condition absent.".
      *>   cite.py --check A.1 "Conditionally required: If the associated
      *>     feature or language element is implemented then this element
      *>     is also required." -> OK A.1
      *> THIS PROGRAM IS THE WITNESS that the condition really is absent: a
      *> name that spells a real NON-COBOL module deployed beside every
      *> WiseOwl COBOL program - the runtime assembly WiseOwl.Cobol.Runtime.dll - is
      *> never located, never called and never given an address.
      *>   cite.py --check 14.9.4.4 "If the program being called is not
      *>     a COBOL program, the rules for program-name formation and for
      *>     locating the program are defined by the implementor." -> OK
      *>     14.9.4.4 3)
      *>   cite.py --check 14.9.4.4 "If the program cannot be located or
      *>     identifier-1 references a zero-length item, the
      *>     EC-PROGRAM-NOT-FOUND exception condition is set to exist."
      *>     -> OK 14.9.4.4 3)
      *>   cite.py --check 8.4.3.13.4 "If the runtime system cannot locate
      *>     the program, the EC-PROGRAM-NOT-FOUND exception condition is
      *>     set to exist and the value of the address-identifier is the
      *>     predefined address NULL." -> OK 8.4.3.13.4 4)
      *> DERIVATION of every .out line:
      *>   CALL-NOT-FOUND  items 13/15: the program cannot be located, so
      *>                   EC-PROGRAM-NOT-FOUND exists and the ON EXCEPTION
      *>                   phrase runs (14.9.4.4 GR3 b), h)).
      *>   PP-NULL         item 142: ADDRESS OF PROGRAM cannot locate it,
      *>                   so the program-pointer is NULL (8.4.3.13.4 GR4).
      *> 2002 dir: ADDRESS OF PROGRAM is 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W59HNCOB.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M-P.
           CALL "WiseOwl.Cobol.Runtime"
               ON EXCEPTION DISPLAY "CALL-NOT-FOUND"
               NOT ON EXCEPTION DISPLAY "CALL-FOUND"
           END-CALL
           SET PP TO ADDRESS OF PROGRAM "WiseOwl.Cobol.Runtime"
           IF PP = NULL
               DISPLAY "PP-NULL"
           ELSE
               DISPLAY "PP-SET"
           END-IF
           GOBACK.
       END PROGRAM W59HNCOB.
*>--- test
*> id: l1_call_unloadable_module_not_found
*> rules: [DOC-A.1-14]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.4.4 GR3 b)/c) (Annex A.1 item 14) — the runtime
      *> resources a CALL checks: the documented set is EMPTY, so a
      *> module file that exists but cannot be loaded is "not located"
      *> (EC-PROGRAM-NOT-FOUND) and EC-PROGRAM-RESOURCES is never raised.
      *>   cite.py --check 14.9.4.4 "The runtime resources that are
      *>     checked in order to determine the availability of the called
      *>     program for execution are defined by the implementor."
      *>     -> OK 3) c)
      *>   cite.py --check 14.9.4.4 "If the program is located but the
      *>     resources necessary to execute the program are not available,
      *>     the EC-PROGRAM-RESOURCES exception condition is set to exist"
      *>     -> OK 3) c)
      *>   cite.py --check 14.9.4.4 "If the program cannot be located or
      *>     identifier-1 references a zero-length item, the
      *>     EC-PROGRAM-NOT-FOUND exception condition is set to exist."
      *>     -> OK 3) b)
      *>   cite.py --check 14.9.4.4 "If the exception condition is any of
      *>     the EC-PROGRAM or EC-EXTERNAL exception conditions and an ON
      *>     EXCEPTION phrase is specified in the CALL statement, control
      *>     is transferred to imperative-statement-1." -> OK 3) h) 1.
      *>   cite.py --check 14.9.4.4 "If checking for the exception
      *>     condition is enabled, and if the exception condition is one
      *>     of the EC-PROGRAM or EC-EXTERNAL exception conditions and an
      *>     ON EXCEPTION phrase is not specified" -> OK 3) h) 2.
      *>   cite.py --check 14.6.13.1.3 "If checking for the exception
      *>     condition is enabled and there is an applicable USE statement
      *>     in the source unit that specifies the exception-name
      *>     associated with the exception condition" -> OK 5)
      *>   cite.py --check 14.9.33.4 "the implicit CONTINUE statement
      *>     immediately follows the end of the statement that was
      *>     executing when control was transferred to the exception
      *>     processing procedure" -> OK 2) a)
      *>   cite.py --check 15.33.3 "A 31-character, left-justified,
      *>     alphanumeric character string that is the exception-name"
      *>     -> OK 1)
      *> THE DETERMINATION PINNED (docs/CONFORMANCE.md DOC-A.1-14): no
      *> runtime resource is checked beyond locating the program; a
      *> callee is located when it is registered - compiled into the run
      *> unit, or a separately compiled module <name>.dll in the
      *> application directory whose registrar has run. A module file
      *> that exists but cannot be loaded has therefore NOT been located:
      *> GR3 b)'s arm, EC-PROGRAM-NOT-FOUND - never EC-PROGRAM-RESOURCES.
      *> THE SHAPE: the program first WRITES a file L1CRSMD.dll holding
      *> text that is not a loadable image into its own directory (the
      *> assign target carries a '.', so it names that file in the
      *> current directory, which is the application directory the
      *> program runs from), then CALLs "L1CRSMD". Checking for every
      *> EC-PROGRAM condition is enabled, and BOTH candidate exceptions
      *> have a declarative, so whichever the CALL raises is visible.
      *> DERIVATION of every .out line:
      *>   SUB-RAN / SUB-CALLED   control: a located COBOL program is
      *>       called with checking on; no resource check refuses it
      *>       (GR3 c) with an empty set) and NOT ON EXCEPTION runs (GR3 i)).
      *>   PLANTED 00   the WRITE of the stand-in module succeeded.
      *>   CALL-1 NOT-FOUND EC-PROGRAM-NOT-FOUND   the file exists but no
      *>       program is registered from it, so the program is not
      *>       located (GR3 b)); ON EXCEPTION runs (GR3 h) 1.) and the
      *>       last exception status names the condition (15.33.3).
      *>   DECL-NF EC-PROGRAM-NOT-FOUND   the same CALL with no ON
      *>       EXCEPTION phrase: checking is enabled, so the applicable
      *>       declarative runs (GR3 h) 2.; 14.6.13.1.3 5)) - the
      *>       NOT-FOUND one, never the RESOURCES one (no DECL-RES line).
      *>   END   RESUME AT NEXT STATEMENT continues after that CALL
      *>       (14.9.33.4 2) a)).
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CRS01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MODF ASSIGN TO "L1CRSMD.dll"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS MOD-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  MODF.
       01  MOD-REC PIC X(24).
       WORKING-STORAGE SECTION.
       01  MOD-FS  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NF-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
       NF-PARA.
           DISPLAY "DECL-NF " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       RES-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       RES-PARA.
           DISPLAY "DECL-RES " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           CALL "L1CRSSUB"
               ON EXCEPTION DISPLAY "SUB-NOT-FOUND"
               NOT ON EXCEPTION DISPLAY "SUB-CALLED"
           END-CALL
           OPEN OUTPUT MODF
           MOVE "NOT A LOADABLE IMAGE" TO MOD-REC
           WRITE MOD-REC
           CLOSE MODF
           DISPLAY "PLANTED " MOD-FS
           CALL "L1CRSMD"
               ON EXCEPTION
                   DISPLAY "CALL-1 NOT-FOUND " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "CALL-1 CALLED"
           END-CALL
           CALL "L1CRSMD"
           DISPLAY "END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CRSSUB.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-RAN"
           GOBACK.
       END PROGRAM L1CRSSUB.
       END PROGRAM L1CRS01.
*>--- test
*> id: l1_random_seed_determination
*> rules: [DOC-A.1-144]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:15.75.3 AR4 — the RANDOM function's SEED VALUE when the FIRST reference in the run
      *> unit does not specify argument-1 (Annex A.1 item 144; docs/CONFORMANCE.md DOC-A.1-144).
      *>
      *> THE RULE. §2023:15.75.3 AR4: "If the first reference to this function in the run unit does
      *> not specify argument-1, the seed value is defined by the implementor." Annex A.1 item
      *> 144 is the one implementor obligation whose VALUE need not be documented, so what a
      *> conforming program can observe about it is exactly this: the branch EXISTS — an
      *> unseeded first reference is legal and yields a value — and the value obeys the
      *> function's own returned-value rules. WiseOwl COBOL's determination is per-process OS
      *> entropy (no fixed seed), which is by construction not reproducible across runs and so
      *> is not, and must not be, spelled as a literal in any golden.
      *>
      *> ⛔ THIS IS THE BRANCH NO OTHER GOLDEN REACHES. conformance:cases/15.75.3-Argument-rules/pb1_intrinsic_formats
      *> exercises r5 and returned-value r2, but its FIRST reference is FUNCTION RANDOM(7), so
      *> r4's precondition ("the first reference ... does not specify argument-1") is false
      *> there. Here the first reference in the run unit is the bare FUNCTION RANDOM below —
      *> §2023:15.75.2's general format `FUNCTION RANDOM [ ( [ argument-1 ] ) ]` makes it a complete
      *> reference — and every later leg is written after it on purpose.
      *>
      *> FIRST  - r4's branch, bounded by §2023:15.75.4 RV1: "The returned value is greater than or
      *>          equal to zero and less than one." The receiving item is SIGNED with two
      *>          integer positions so a negative or out-of-range result survives the store and
      *>          is caught by the test rather than being masked by truncation into range.
      *> NEXT   - §2023:15.75.3 AR5: "In each case, subsequent references without specifying
      *>          argument-1 return the next number in the current sequence" — the sequence r4
      *>          started is a real sequence and keeps returning r1-legal values.
      *> RESEED - §2023:15.75.3 AR3: "If a subsequent reference specifies argument-1, a new sequence
      *>          of pseudo-random numbers is started", and §2023:15.75.4 RV2: "For a given seed
      *>          value on a given implementation, the sequence of pseudo-random numbers will
      *>          always be the same." Two consecutive references that each specify seed 7
      *>          therefore each start seed 7's sequence and each return its FIRST number, so
      *>          the two values are EQUAL. This is the leg that proves the unseeded start of
      *>          FIRST did not leave the generator in a state that a re-seed cannot displace.
      *> SEED0  - the lowest seed §2023:15.75.3 AR2 admits ("it shall be zero or a positive integer")
      *>          and the low end of the domain subset §2023:15.75.4 RV3 requires ("shall include the
      *>          values from 0 through at least 32767"), still bounded by r1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RNDSD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V1 PIC S9(2)V9(9).
       01 V2 PIC S9(2)V9(9).
       01 OK PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE V1 = FUNCTION RANDOM
           MOVE "NO" TO OK
           IF V1 >= 0 AND V1 < 1
               MOVE "YES" TO OK
           END-IF
           DISPLAY "FIRST=" OK
           COMPUTE V2 = FUNCTION RANDOM
           MOVE "NO" TO OK
           IF V2 >= 0 AND V2 < 1
               MOVE "YES" TO OK
           END-IF
           DISPLAY "NEXT=" OK
           COMPUTE V1 = FUNCTION RANDOM(7)
           COMPUTE V2 = FUNCTION RANDOM(7)
           MOVE "NO" TO OK
           IF V1 = V2
               MOVE "YES" TO OK
           END-IF
           DISPLAY "RESEED=" OK
           COMPUTE V1 = FUNCTION RANDOM(0)
           MOVE "NO" TO OK
           IF V1 >= 0 AND V1 < 1
               MOVE "YES" TO OK
           END-IF
           DISPLAY "SEED0=" OK
           STOP RUN.
*>--- test
*> id: pb669_lock_visibility_plain_connector
*> rules: [DOC-A.1-152, DOC-A.1-153, GR-9.1.16-p9]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB669V.
      *> kb/Work PB669. A locked record is inaccessible to EVERY other
      *> file connector, not only to the ones that declared a posture.
      *> ISO 9.1.16: "While locked by a given file connector, a record
      *> is not accessible to another file connector in the same or a
      *> different run unit, except by the execution of a READ statement
      *> with the IGNORING LOCK phrase." The sentence carries NO
      *> qualification on the reading connector's own LOCK MODE clause,
      *> and 12.4.5.9.4 GR1 a) / b) 1. are worded to say only that no
      *> record locks are SET through such a connector. The connector
      *> that SETS no lock still SEES every other connector's locks: it
      *> asks for none (no WITH LOCK phrase anywhere below), and this
      *> golden measures what it is refused.
      *>
      *> RE-DERIVED BY kb/Work PB322 (determination A). This golden used
      *> to open F-B with NEITHER a SHARING NOR a LOCK MODE clause, beside
      *> F-A, in the I-O mode. With no sharing phrase and no SHARING
      *> clause a connector opened I-O is SHARING WITH NO OTHER
      *> (9.1.15 / 14.9.27.4 GR23, docs/CONFORMANCE.md DOC-A.1-131), and
      *> Table 19 refuses it beside any other connector, so a clause-less
      *> I-O connector can never be open next to a locker. F-B therefore
      *> now takes its sharing mode from the OPEN's SHARING WITH ALL OTHER
      *> phrase (14.9.27.4 GR23), which 14.9.27.3 SR8 allows only beside
      *> a LOCK MODE clause in F-B's file control entry; F-B writes
      *> LOCK MODE IS MANUAL and never asks for a lock. The truly
      *> clause-less reader of a locked record is
      *> 2002/pb322_clauseless_reader_sees_record_lock.
      *>
      *> Before PB669 every governed verb in FileRegistry returned to
      *> the UNGOVERNED body when the connector was absent from the
      *> opt-in posture map, so READB, REWB and DELB below all answered
      *> '00' and DELB actually REMOVED a record another connector held
      *> locked. The same opt-in-overlay shape PB321 removed from OPEN.
      *>
      *> EXPECTED VALUES, COMPUTED FROM THE RULES:
      *>   READB  '51' - 14.9.30.4 GR9 with no RETRY phrase is the
      *>          record operation conflict condition (9.1.13.8 item 1).
      *>          Only the STATUS is displayed: GR10 c) makes the record
      *>          area's content undefined after the conflict.
      *>   IGNB   '00' ALPHA - 14.9.30.4 GR12, "the requested record is
      *>          made available, even if it is locked". The phrase is
      *>          admissible because F-B's effective LOCK MODE is not
      *>          AUTOMATIC (14.9.30.3 SR4).
      *>   REWB   '51' - 14.9.35.4 GR11, "the record identified for
      *>          rewriting is locked by another file connector"; GR14
      *>          then leaves the record and the record area unaffected.
      *>   DELB   '51' - 14.9.10.4 GR6, "the record identified for
      *>          deletion is locked by another file connector".
      *>   READB2 '00' - GR9 names the record IDENTIFIED for access, so
      *>          an unlocked record of the same physical file is
      *>          unaffected; record 2 is not locked.
      *>   READA2 '00' - the REVERSE direction. F-B sets no lock at all
      *>          (12.4.5.9.4 GR1 b) 2., above), so the MANUAL connector
      *>          reads the record F-B just read with no conflict.
      *>   AFTER  '00' ALPHA - 14.9.47 GR1: UNLOCK releases every record
      *>          lock F-A holds, and record 1 is available again with
      *>          the content REWB failed to replace.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "pb669v.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS A-KEY
               FILE STATUS IS A-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-B ASSIGN TO "pb669v.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS B-KEY
               FILE STATUS IS B-ST
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 A-KEY PIC 9(4).
       01 B-KEY PIC 9(4).
       01 A-ST  PIC XX.
       01 B-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-B.
           MOVE 1 TO B-KEY. MOVE "ALPHA" TO B-REC. WRITE B-REC.
           MOVE 2 TO B-KEY. MOVE "BRAVO" TO B-REC. WRITE B-REC.
           CLOSE F-B.
           OPEN I-O F-A. DISPLAY "OPENA=" A-ST.
           OPEN I-O SHARING WITH ALL OTHER F-B. DISPLAY "OPENB=" B-ST.
           MOVE 1 TO A-KEY. READ F-A WITH LOCK.
           DISPLAY "READA=" A-ST " " A-REC.
           MOVE 1 TO B-KEY. READ F-B.
           DISPLAY "READB=" B-ST.
           MOVE 1 TO B-KEY. READ F-B IGNORING LOCK.
           DISPLAY "IGNB=" B-ST " " B-REC.
           MOVE 1 TO B-KEY. MOVE "ZULU " TO B-REC. REWRITE B-REC.
           DISPLAY "REWB=" B-ST.
           MOVE 1 TO B-KEY. DELETE F-B RECORD.
           DISPLAY "DELB=" B-ST.
           MOVE 2 TO B-KEY. READ F-B.
           DISPLAY "READB2=" B-ST " " B-REC.
           MOVE 2 TO A-KEY. READ F-A.
           DISPLAY "READA2=" A-ST " " A-REC.
           UNLOCK F-A.
           MOVE 1 TO B-KEY. READ F-B.
           DISPLAY "AFTER=" B-ST " " B-REC.
           CLOSE F-A. CLOSE F-B.
           STOP RUN.
*>--- test
*> id: pb1586_tab_free_form
*> rules: [DOC-A.1-157]
*> accept: [2023]
*> portable: unverified
*>---
*> DOC-A.1-157: in free form a TAB also advances to the next tab stop, so TAB-indented
*> lines are ordinary free-form lines (kb/Work PB1586).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1586FR.
DATA DIVISION.
WORKING-STORAGE SECTION.
	01 N PIC 9 VALUE 7.
PROCEDURE DIVISION.
	DISPLAY "FREE-TAB-OK".
		IF N = 7
			DISPLAY "N7"
		END-IF.
	GOBACK.
END PROGRAM PB1586FR.
*>--- test
*> id: pb1586_tab_in_literal
*> rules: [DOC-A.1-157]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 6.1 1) c) leaves the meaning of lines and character positions to the
*> implementor; DOC-A.1-157 makes a TAB (U+0009) advance to the next tab stop (positions 1,
*> 9, 17, ...) EVERYWHERE, an alphanumeric literal included (owner decision kb/Work R55):
*> the TAB is an input-medium positioning control, not a character of the literal. A
*> program that wants the character writes X"09" (hexadecimal literal, 8.3.3.2).
*> L: the TAB is at 0-based position 27, so it fills 27..31: the literal is
*>    [A + 5 spaces + B]  (9 characters, exactly PIC X(9)).
*> S: a TAB after the opening apostrophe at position 8 fills 9..15: 7 spaces.
*> F: X"09" is a TAB CHARACTER, not a space: DIFF.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1586LT.
DATA DIVISION.
WORKING-STORAGE SECTION.
    01 L PIC X(9) VALUE "[A	B]".
01 F PIC X VALUE X"09".
PROCEDURE DIVISION.
    DISPLAY L.
DISPLAY '	X'.
    IF F = SPACE DISPLAY "SAME" ELSE DISPLAY "DIFF" END-IF.
    GOBACK.
END PROGRAM PB1586LT.
*>--- test
*> id: l1_call_foreign_module_not_located
*> rules: [DOC-A.1-16]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.4.4 GR3 b)/g) (Annex A.1 item 16) — CALL of a
      *> non-COBOL program: the documented determination is that no
      *> non-COBOL program is ever located, so the CALL takes the
      *> EC-PROGRAM-NOT-FOUND arm.
      *>   cite.py --check 14.9.4.4 "If the program being called is not a
      *>     COBOL program, the rules for program-name formation and for
      *>     locating the program are defined by the implementor." -> OK 3)
      *>   cite.py --check 14.9.4.4 "If the called program is a COBOL
      *>     program, its execution is described in 14.2, Procedure
      *>     division structure; otherwise the execution is defined by the
      *>     implementor." -> OK 3) g)
      *>   cite.py --check 14.9.4.4 "If the program cannot be located or
      *>     identifier-1 references a zero-length item, the
      *>     EC-PROGRAM-NOT-FOUND exception condition is set to exist."
      *>     -> OK 3) b)
      *>   cite.py --check 14.9.4.4 "If the exception condition is any of
      *>     the EC-PROGRAM or EC-EXTERNAL exception conditions and an ON
      *>     EXCEPTION phrase is specified in the CALL statement, control
      *>     is transferred to imperative-statement-1." -> OK 3) h) 1.
      *>   cite.py --check 14.9.4.4 "otherwise, control is transferred to
      *>     the end of the CALL statement or, if the NOT ON EXCEPTION
      *>     phrase is specified, to imperative-statement-2." -> OK 3) i)
      *>   cite.py --check 14.6.13.1.1 "the last exception status is set
      *>     to indicate that exception condition" -> OK
      *>   cite.py --check 15.33.3 "A 31-character, left-justified,
      *>     alphanumeric character string that is the exception-name"
      *>     -> OK 1)
      *> THE DETERMINATION PINNED (docs/CONFORMANCE.md DOC-A.1-16): a CALL
      *> resolves only to a WiseOwl COBOL program; every other target - a
      *> .NET assembly present in the application directory (the runtime
      *> assembly WiseOwl.Cobol.Runtime.dll, deployed beside every WiseOwl COBOL
      *> program) named by a literal or held in an identifier - is not
      *> located, so GR3 g)'s non-COBOL branch is never reached.
      *> Checking for EC-PROGRAM is enabled by the TURN below, so the
      *> exception is raised and the last exception status names it.
      *> DERIVATION of every .out line:
      *>   SUB-RAN / SUB-CALLED  control: a located COBOL program (the
      *>       contained L1CNCSUB) is called - GR3 g) - and on return
      *>       NOT ON EXCEPTION runs - GR3 i). So CALL itself works.
      *>   LIT-NOT-FOUND EC-PROGRAM-NOT-FOUND   the literal names the
      *>       non-COBOL assembly; not located - GR3 b) - so ON EXCEPTION
      *>       runs - GR3 h) 1. - and NOT ON EXCEPTION does not; the
      *>       status is the exception-name, left-justified (15.33.3; the
      *>       runner trims the trailing spaces).
      *>   ID-NOT-FOUND EC-PROGRAM-NOT-FOUND    the same name held in an
      *>       identifier (GR3 b) first bullet) - the same arm.
      *>   END   control continues at the end of each CALL (GR3 h) 1.).
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CNC01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(21) VALUE "WiseOwl.Cobol.Runtime".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1CNCSUB"
               ON EXCEPTION DISPLAY "SUB-NOT-FOUND"
               NOT ON EXCEPTION DISPLAY "SUB-CALLED"
           END-CALL
           CALL "WiseOwl.Cobol.Runtime"
               ON EXCEPTION
                   DISPLAY "LIT-NOT-FOUND " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "LIT-CALLED"
           END-CALL
           CALL WS-NAME
               ON EXCEPTION
                   DISPLAY "ID-NOT-FOUND " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "ID-CALLED"
           END-CALL
           DISPLAY "END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CNCSUB.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-RAN"
           GOBACK.
       END PROGRAM L1CNCSUB.
       END PROGRAM L1CNC01.
*>--- test
*> id: doc_a1_17_call_other_effects
*> rules: [DOC-A.1-17]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.4.4 GR3h.2 (Annex A.1 item 17) - the other effects
      *> of a CALL that was not successful, whose condition is handled by
      *> exception processing (checking enabled, no ON EXCEPTION phrase).
      *>   cite.py --check 14.9.4.4 "any applicable exception processing
      *>     statements are executed. If control is returned from these
      *>     statements, control is then transferred to the end of the
      *>     CALL statement." -> OK 3) h) 2.
      *>   cite.py --check 14.9.4.4 "All other effects of the CALL
      *>     statement are defined by the implementor." -> OK 3) h) 2.
      *> THE DETERMINATION PINNED (docs/CONFORMANCE.md DOC-A.1-17): none
      *> beyond the transfer of control. No program is activated, every
      *> USING argument and the RETURNING item keep the values they held
      *> before the CALL, NOT ON EXCEPTION is not executed, and the last
      *> exception status names the condition. This case drives every
      *> condition GR3 h) 2. reaches for a CALL: the five EC-PROGRAM
      *> conditions and EC-EXTERNAL's CALL-time one. Its 2002/2014 twin,
      *> without EC-EXTERNAL (a 2023 name), is
      *> doc_a1_17_call_other_effects_2002.
      *> Each declarative ends with RESUME AT NEXT STATEMENT (§2023:14.9.33.4
      *> GR2), so control returns from it. Without RESUME a fatal
      *> condition's declarative has no next executable statement and
      *> the run unit ends abnormally (cite.py --check 14.6.3 "In the
      *> declarative section for a fatal exception condition, there is
      *> no next executable statement" -> OK 3)).
      *> DERIVATION of every .out line:
      *>   A117OK-RAN / NOT-ON-EXCEPTION / CONTROL X=ZZZZ R=0009
      *>       control: a conforming CALL activates A117OK, which stores
      *>       into both, and NOT ON EXCEPTION runs (GR3 i)). So the
      *>       "X=ABCD R=1234" lines below are not a CALL that does nothing.
      *>   DECL EC-PROGRAM-NOT-FOUND / NOT-FOUND X=ABCD R=1234
      *>       no program A117NOPE (GR3 b)); the declarative runs, then
      *>       the end of the CALL: X and R untouched, no NOT ON EXCEPTION.
      *>       EXCEPTION-STATUS is 31 characters, left-justified (15.33.3;
      *>       the runner trims the trailing spaces; cite.py --check
      *>       14.6.13.1.1 "the last exception status is set to indicate
      *>       that exception condition" -> OK).
      *>   DECL EC-PROGRAM-PTR-NULL / PTR-NULL X=ABCD R=1234
      *>       cite.py --check 14.9.4.4 "the EC-PROGRAM-PTR-NULL exception
      *>       condition is set to exist" -> OK 3).
      *>   DECL EC-PROGRAM-ARG-MISMATCH / ARG-MISMATCH X=ABCD R=1234
      *>       one argument against A117AM's two required formals;
      *>       cite.py --check 14.9.4.4 "the EC-PROGRAM-ARG-MISMATCH
      *>       exception condition is set to exist if checking for it is
      *>       enabled in both the activated program and activating runtime
      *>       element" -> OK 3) d). A117AM-RAN is not displayed.
      *>   DECL EC-EXTERNAL-FORMAT-CONFLICT / FORMAT-CONFLICT X=ABCD R=1234
      *>       XE is PIC 9(4) here and PIC X(6) in A117FC (GR3 e), row
      *>       "Correspondence of external data item formats" -> OK 3));
      *>       checking is enabled in both before the Environment division
      *>       (cite.py --check 14.8.4.1 "the EC-EXTERNAL exception
      *>       conditions to be checked shall be enabled in both the
      *>       activating and activated runtime elements" -> OK).
      *>       A117FC-RAN is not displayed.
      *>   DECL EC-PROGRAM-RESOURCES / RESOURCES X=ABCD
      *>       NOT-ON-EXCEPTION=NO  ACTIVATED=NO
      *>       the recursive A117DP calls itself until an activation's
      *>       stack reserve is not left (GR3 c); the one resource checked,
      *>       docs/CONFORMANCE.md DOC-A.1-14). At the failing level its
      *>       own declarative runs once; afterwards the argument LX holds
      *>       ABCD, NOE was not set and no entry was counted. (NOE is
      *>       PIC X(3), hence the two spaces.) Each level passes its own
      *>       LOCAL-STORAGE item, not its formal: a formal passed on by
      *>       reference through every level is kb/Work PB4768.
      *>   RESOURCES-RETURNED X=ABCD
      *>       every level above the failing one returned normally.
      *>   DECL EC-PROGRAM-RECURSIVE-CALL / RECURSIVE-CALL X=ABCD R=1234
      *>       A117RB calls the active, non-recursive A117M (cite.py
      *>       --check 14.9.4.4 "If the program being called is in the
      *>       active state and that program does not have the recursive
      *>       attribute, the EC-PROGRAM-RECURSIVE-CALL exception condition
      *>       is set to exist" -> OK 3) f)); A117RB's own declarative runs
      *>       and A117M is not re-entered.
      *>   END EC-PROGRAM-RECURSIVE-CALL
      *>       back in A117M the last exception status, which is the run
      *>       unit's (cite.py --check 14.6.13.1.1 "a last exception status
      *>       exists for the entire run unit" -> OK), still names the last
      *>       condition: A117RB's successful return does not reset it.
       >>TURN EC-PROGRAM CHECKING ON
       >>TURN EC-EXTERNAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 R PIC 9(4).
       01 XE PIC 9(4) IS EXTERNAL.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-PROG SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM EC-EXTERNAL.
       H-PROG-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M.
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "A117OK" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "CONTROL X=" X " R=" R
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "A117NOPE" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "NOT-FOUND X=" X " R=" R
           MOVE "ABCD" TO X MOVE 1234 TO R
           SET PP TO NULL
           CALL PP USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "PTR-NULL X=" X " R=" R
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "A117AM" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "ARG-MISMATCH X=" X " R=" R
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "A117FC" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "FORMAT-CONFLICT X=" X " R=" R
           MOVE "ABCD" TO X
           CALL "A117DP" USING X
           DISPLAY "RESOURCES-RETURNED X=" X
           CALL "A117RB"
           DISPLAY "END " FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END PROGRAM A117M.

       >>TURN EC-PROGRAM CHECKING ON
       >>TURN EC-EXTERNAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC 9(4) IS EXTERNAL.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
       P.
           DISPLAY "A117OK-RAN"
           MOVE "ZZZZ" TO L-A MOVE 9 TO L-R
           GOBACK.
       END PROGRAM A117OK.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117AM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       01 L-B PIC X(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B RETURNING L-R.
       P.
           DISPLAY "A117AM-RAN"
           MOVE "ZZZZ" TO L-A MOVE 9 TO L-R
           GOBACK.
       END PROGRAM A117AM.

       >>TURN EC-EXTERNAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117FC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC X(6) IS EXTERNAL.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
       P.
           DISPLAY "A117FC-RAN"
           MOVE "ZZZZ" TO L-A MOVE 9 TO L-R
           GOBACK.
       END PROGRAM A117FC.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117RB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 R PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-RB SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM.
       H-RB-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           CALL "A117M" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "RECURSIVE-CALL X=" X " R=" R
           GOBACK.
       END PROGRAM A117RB.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117DP RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ENTRIES    PIC 9(9) VALUE 0.
       01 FAIL-DEPTH PIC 9(9) VALUE 0.
       01 DEPTH      PIC 9(9) VALUE 0.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH   PIC 9(9).
       01 PRE-ENTRIES PIC 9(9).
       01 NOE        PIC X(3) VALUE "NO".
       01 LX         PIC X(4) VALUE "ABCD".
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
           ADD 1 TO ENTRIES ADD 1 TO DEPTH
           MOVE DEPTH TO MY-DEPTH
           MOVE ENTRIES TO PRE-ENTRIES
           CALL "A117DP" USING LX
               NOT ON EXCEPTION MOVE "YES" TO NOE
           END-CALL
           IF MY-DEPTH = FAIL-DEPTH
               IF ENTRIES = PRE-ENTRIES
                   DISPLAY "RESOURCES X=" LX " NOT-ON-EXCEPTION=" NOE
                       " ACTIVATED=NO"
               ELSE
                   DISPLAY "RESOURCES ACTIVATED=YES"
               END-IF
           END-IF
           SUBTRACT 1 FROM DEPTH
           GOBACK.
       END PROGRAM A117DP.
*>--- test
*> id: doc_a1_17_call_other_effects_2002
*> rules: [DOC-A.1-17]
*> accept: [2002, 2014]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.4.4 GR3h.2 (Annex A.1 item 17) - the other effects
      *> of a CALL that was not successful, whose condition is handled by
      *> exception processing (checking enabled, no ON EXCEPTION phrase).
      *>   cite.py --check 14.9.4.4 "any applicable exception processing
      *>     statements are executed. If control is returned from these
      *>     statements, control is then transferred to the end of the
      *>     CALL statement." -> OK 3) h) 2.
      *>   cite.py --check 14.9.4.4 "All other effects of the CALL
      *>     statement are defined by the implementor." -> OK 3) h) 2.
      *> THE DETERMINATION PINNED (docs/CONFORMANCE.md DOC-A.1-17): none
      *> beyond the transfer of control. No program is activated, every
      *> USING argument and the RETURNING item keep the values they held
      *> before the CALL, NOT ON EXCEPTION is not executed, and the last
      *> exception status names the condition. This case drives every
      *> condition GR3 h) 2. reaches for a CALL in 2002 and 2014: the five
      *> EC-PROGRAM conditions. EC-EXTERNAL is a 2023 name; its arm is in
      *> the 2023 twin, doc_a1_17_call_other_effects.
      *> Each declarative ends with RESUME AT NEXT STATEMENT (§2023:14.9.33.4
      *> GR2), so control returns from it. Without RESUME a fatal
      *> condition's declarative has no next executable statement and
      *> the run unit ends abnormally (cite.py --check 14.6.3 "In the
      *> declarative section for a fatal exception condition, there is
      *> no next executable statement" -> OK 3)).
      *> DERIVATION of every .out line:
      *>   A117OK-RAN / NOT-ON-EXCEPTION / CONTROL X=ZZZZ R=0009
      *>       control: a conforming CALL activates A117OK, which stores
      *>       into both, and NOT ON EXCEPTION runs (GR3 i)). So the
      *>       "X=ABCD R=1234" lines below are not a CALL that does nothing.
      *>   DECL EC-PROGRAM-NOT-FOUND / NOT-FOUND X=ABCD R=1234
      *>       no program A117NOPE (GR3 b)); the declarative runs, then
      *>       the end of the CALL: X and R untouched, no NOT ON EXCEPTION.
      *>       EXCEPTION-STATUS is 31 characters, left-justified (15.33.3;
      *>       the runner trims the trailing spaces; cite.py --check
      *>       14.6.13.1.1 "the last exception status is set to indicate
      *>       that exception condition" -> OK).
      *>   DECL EC-PROGRAM-PTR-NULL / PTR-NULL X=ABCD R=1234
      *>       cite.py --check 14.9.4.4 "the EC-PROGRAM-PTR-NULL exception
      *>       condition is set to exist" -> OK 3).
      *>   DECL EC-PROGRAM-ARG-MISMATCH / ARG-MISMATCH X=ABCD R=1234
      *>       one argument against A117AM's two required formals;
      *>       cite.py --check 14.9.4.4 "the EC-PROGRAM-ARG-MISMATCH
      *>       exception condition is set to exist if checking for it is
      *>       enabled in both the activated program and activating runtime
      *>       element" -> OK 3) d). A117AM-RAN is not displayed.
      *>   DECL EC-PROGRAM-RESOURCES / RESOURCES X=ABCD
      *>       NOT-ON-EXCEPTION=NO  ACTIVATED=NO
      *>       the recursive A117DP calls itself until an activation's
      *>       stack reserve is not left (GR3 c); the one resource checked,
      *>       docs/CONFORMANCE.md DOC-A.1-14). At the failing level its
      *>       own declarative runs once; afterwards the argument LX holds
      *>       ABCD, NOE was not set and no entry was counted. (NOE is
      *>       PIC X(3), hence the two spaces.) Each level passes its own
      *>       LOCAL-STORAGE item, not its formal: a formal passed on by
      *>       reference through every level is kb/Work PB4768.
      *>   RESOURCES-RETURNED X=ABCD
      *>       every level above the failing one returned normally.
      *>   DECL EC-PROGRAM-RECURSIVE-CALL / RECURSIVE-CALL X=ABCD R=1234
      *>       A117RB calls the active, non-recursive A117M (cite.py
      *>       --check 14.9.4.4 "If the program being called is in the
      *>       active state and that program does not have the recursive
      *>       attribute, the EC-PROGRAM-RECURSIVE-CALL exception condition
      *>       is set to exist" -> OK 3) f)); A117RB's own declarative runs
      *>       and A117M is not re-entered.
      *>   END EC-PROGRAM-RECURSIVE-CALL
      *>       back in A117M the last exception status, which is the run
      *>       unit's (cite.py --check 14.6.13.1.1 "a last exception status
      *>       exists for the entire run unit" -> OK), still names the last
      *>       condition: A117RB's successful return does not reset it.
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 R PIC 9(4).
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-PROG SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM.
       H-PROG-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M.
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "A117OK" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "CONTROL X=" X " R=" R
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "A117NOPE" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "NOT-FOUND X=" X " R=" R
           MOVE "ABCD" TO X MOVE 1234 TO R
           SET PP TO NULL
           CALL PP USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "PTR-NULL X=" X " R=" R
           MOVE "ABCD" TO X MOVE 1234 TO R
           CALL "A117AM" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "ARG-MISMATCH X=" X " R=" R
           MOVE "ABCD" TO X
           CALL "A117DP" USING X
           DISPLAY "RESOURCES-RETURNED X=" X
           CALL "A117RB"
           DISPLAY "END " FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END PROGRAM A117M.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
       P.
           DISPLAY "A117OK-RAN"
           MOVE "ZZZZ" TO L-A MOVE 9 TO L-R
           GOBACK.
       END PROGRAM A117OK.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117AM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       01 L-B PIC X(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B RETURNING L-R.
       P.
           DISPLAY "A117AM-RAN"
           MOVE "ZZZZ" TO L-A MOVE 9 TO L-R
           GOBACK.
       END PROGRAM A117AM.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117RB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 R PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-RB SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM.
       H-RB-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           CALL "A117M" USING X RETURNING R
               NOT ON EXCEPTION DISPLAY "NOT-ON-EXCEPTION"
           END-CALL
           DISPLAY "RECURSIVE-CALL X=" X " R=" R
           GOBACK.
       END PROGRAM A117RB.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A117DP RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ENTRIES    PIC 9(9) VALUE 0.
       01 FAIL-DEPTH PIC 9(9) VALUE 0.
       01 DEPTH      PIC 9(9) VALUE 0.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH   PIC 9(9).
       01 PRE-ENTRIES PIC 9(9).
       01 NOE        PIC X(3) VALUE "NO".
       01 LX         PIC X(4) VALUE "ABCD".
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
           ADD 1 TO ENTRIES ADD 1 TO DEPTH
           MOVE DEPTH TO MY-DEPTH
           MOVE ENTRIES TO PRE-ENTRIES
           CALL "A117DP" USING LX
               NOT ON EXCEPTION MOVE "YES" TO NOE
           END-CALL
           IF MY-DEPTH = FAIL-DEPTH
               IF ENTRIES = PRE-ENTRIES
                   DISPLAY "RESOURCES X=" LX " NOT-ON-EXCEPTION=" NOE
                       " ACTIVATED=NO"
               ELSE
                   DISPLAY "RESOURCES ACTIVATED=YES"
               END-IF
           END-IF
           SUBTRACT 1 FROM DEPTH
           GOBACK.
       END PROGRAM A117DP.
