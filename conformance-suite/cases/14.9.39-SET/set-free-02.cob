*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb465_set_pointer_range_ec
*> rules: [GR-14.9.39.4-19, GR-14.9.39.4-20, DOC-A.1-216]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB465 - SET pointer UP/DOWN BY states TWO rules over one statement, and they are two rules
      *> with two exception conditions. 14.9.39.4 GR19 tests the AMOUNT's value: "If arithmetic-expression-3
      *> does not evaluate to an integer, the EC-SIZE-ADDRESS exception condition is set to exist, the
      *> execution of the SET statement is unsuccessful, and the content of identifier-9 is unchanged."
      *> GR20 tests the RESULTING ADDRESS: "... If this new address is outside the range of values allowed by
      *> the implementor for a data-pointer data item, the EC-RANGE-PTR exception condition is set to exist and
      *> the value of the data item referenced by identifier-9 is unchanged."
      *>
      *> SET pointer UP/DOWN BY is a COBOL-2002 introduction (ConstructRegistry pointer-arithmetic-2002), and
      *> so is the exception-condition mechanism it needs (>>TURN, 7.3.25), so 2002 is where the rule's own
      *> behaviour is pinned. The text of GR19 and GR20 is unchanged across 2002, 2014 and 2023.
      *>
      *> The implementor range GR20 names is docs/CONFORMANCE.md 7 DOC-A.1-216: the signed 64-bit interval of
      *> character-position displacements. 1.0E19 exceeds it and IS an integer, which is exactly the case the
      *> two rules had been conflated over - it used to set EC-SIZE-ADDRESS and abort the run unit.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> A=[C]       2.0 IS an integer value, so GR19's antecedent is FALSE and GR20 displaces the address by
      *>             2 character positions. BUF position 3 holds "C".
      *> SIZE=...    2.5 does not evaluate to an integer: GR19 sets EC-SIZE-ADDRESS, Table 13 makes it Fatal,
      *>             the declarative runs and RESUME AT NEXT STATEMENT (14.9.33) continues. FUNCTION
      *>             EXCEPTION-STATUS returns the name in a 31-character alphanumeric field, space-padded.
      *> B=[C]       GR19's other two consequents: unsuccessful, identifier-9 unchanged - still position 3.
      *> RANGE=...   1.0E19 IS an integer, so GR19 does not apply; the address it would produce is outside the
      *>             implementor range, so GR20 sets EC-RANGE-PTR instead. Same 31-character field.
      *> C=[C]       GR20's other consequent: "the value of the data item referenced by identifier-9 is
      *>             unchanged" - still position 3.
      *> D=[A]       DOWN BY 2 decrements by 2 (GR20), back to position 1.
       >>TURN EC-SIZE-ADDRESS CHECKING ON
       >>TURN EC-RANGE-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB465SETPTR02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BUF PIC X(8) VALUE "ABCDEFGH".
       01 P USAGE POINTER.
       01 TWO-EXACT PIC 9V9 VALUE 2.0.
       01 TWO-HALF  PIC 9V9 VALUE 2.5.
       01 HUGE-AMT  USAGE FLOAT-LONG VALUE 1.0E19.
       LINKAGE SECTION.
       01 W PIC X(1) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HSIZE SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ADDRESS.
       HSIZE-P.
           DISPLAY "SIZE=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       HRANGE SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-PTR.
       HRANGE-P.
           DISPLAY "RANGE=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET P TO ADDRESS OF BUF.
           SET P UP BY TWO-EXACT.
           SET ADDRESS OF W TO P.
           DISPLAY "A=[" W "]".
           SET P UP BY TWO-HALF.
           SET ADDRESS OF W TO P.
           DISPLAY "B=[" W "]".
           SET P UP BY HUGE-AMT.
           SET ADDRESS OF W TO P.
           DISPLAY "C=[" W "]".
           SET P DOWN BY 2.
           SET ADDRESS OF W TO P.
           DISPLAY "D=[" W "]".
           GOBACK.
END PROGRAM PB465SETPTR02.
*>--- test
*> id: pb459_set_index_amount_ec
*> rules: [GR-14.9.39.4-2, GR-14.9.39.4-3, GR-14.9.39.4-4, DOC-A.1-128]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB459 - the CHECKING-ON twin of pb459_set_index_amount_guards: the two conditions the SET
      *> amount rules name are now RAISED and reach a USE AFTER EXCEPTION CONDITION declarative.
      *>
      *> ISO 14.9.39.4 GR2 a) 1. a / GR3 name EC-BOUND-SUBSCRIPT for a non-integer amount; GR2 a) 1. b and
      *> GR4 a) name EC-RANGE-INDEX for a value or result "outside the limit specified in General rule 2 of
      *> 13.18.38, OCCURS clause". ISO 13.18.38.4 GR2 makes that limit the implementor's index range and names
      *> the three statements it governs: "An index may be modified only by a PERFORM VARYING statement, a
      *> SEARCH statement, and a SET statement." Both conditions are Fatal in Table 13, so the declarative runs
      *> and RESUME AT NEXT STATEMENT (14.9.33) keeps the run unit alive past it.
      *>
      *> Before PB459 EC-RANGE-INDEX had NO raise site anywhere in the compiler - the catalog carried its
      *> Table 13 row and a >>FLAG-02 flagger asked whether it was enabled, so it read as wired while it could
      *> never occur - and the two EC-BOUND-SUBSCRIPT arms could not fire either, because the emitter narrowed
      *> the amount with a (long) cast before anything could test it.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> SUB=        SET IX TO 2 succeeds; SET IX UP BY 1.5 violates GR3, so EC-BOUND-SUBSCRIPT is set to exist
      *>             and the declarative reports it. FUNCTION EXCEPTION-STATUS (15.32.3) returns the name in a
      *>             31-character alphanumeric field, so it is space-padded to 31.
      *> AFTER-SUB   GR3's other two consequents still hold after the declarative resumes: the SET was
      *>             unsuccessful and IX is unchanged => +0000000000000000002.
      *> RANGE=      SET IX TO 1 then UP BY 9223372036854775800 leaves IX at 9223372036854775801 (inside the
      *>             range). UP BY 100 would make it 9223372036854775901, outside it, so GR4 a) sets
      *>             EC-RANGE-INDEX and the declarative reports it.
      *> AFTER-RANGE GR4 a)'s other two consequents: unsuccessful, receiving operand unchanged =>
      *>             +9223372036854775801.
      *>
      *>   SUB=EC-BOUND-SUBSCRIPT
      *>   AFTER-SUB=+0000000000000000002
      *>   RANGE=EC-RANGE-INDEX
      *>   AFTER-RANGE=+9223372036854775801
      *> (each status line padded to 31 characters)
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB459SETIXEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9(2) OCCURS 5 TIMES INDEXED BY IX.
       01 FRAC PIC 9V9 VALUE 1.5.
       01 N PIC S9(19) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HSUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       HSUB-P.
           DISPLAY "SUB=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       HRANGE SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       HRANGE-P.
           DISPLAY "RANGE=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET IX TO 2.
           SET IX UP BY FRAC.
           SET N TO IX.
           DISPLAY "AFTER-SUB=" N.
           SET IX TO 1.
           SET IX UP BY 9223372036854775800.
           SET IX UP BY 100.
           SET N TO IX.
           DISPLAY "AFTER-RANGE=" N.
           GOBACK.
END PROGRAM PB459SETIXEC.
*>--- test
*> id: pb64t1_save_restore_locale
*> rules: [GR-14.9.39.4-21, GR-14.9.39.4-22, GR-14.9.39.4-23, GR-14.9.39.4-26, GR-14.9.39.4-27]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.9.39 Format 12 (save-locale) + Format 11 through the pointer — `SET identifier-11 TO LOCALE {LC_ALL |
      *> USER-DEFAULT}` (14.9.39.4 GR26/GR27) and `SET LOCALE category… TO identifier-10` (GR23a, GR21) — increment T1 of
      *> docs/rearchitecture/DESIGN-locale-facility.md (kb/Work PB64; Annex A.4.9 item 9). DETERMINATION L4: the saved
      *> locale is a MANAGED HANDLE in the data-pointer, never an address.
      *>
      *> What each line proves:
      *>   SAVED  — GR26: LC_ALL saves the CURRENT locale (root in every category) into P1; switching LC_COLLATE to ES
      *>            afterwards does not touch the snapshot ("nz" < "ñu" now).
      *>   BACK   — GR23a with identifier-10: LC_COLLATE TO P1 restores the saved root collation ("nz" > "ñu").
      *>   PART   — a saved locale is PER CATEGORY (a snapshot of a state): with LC_COLLATE=ES and LC_TIME=root saved
      *>            into P2, then everything reset to SYSTEM-DEFAULT, LC_COLLATE TO P2 brings back SPANISH collation
      *>            (the snapshot's LC_COLLATE), while LC_TIME TO P2 would bring back root — 14.6.6 r3 at restore time.
      *>   UDSAVE — GR27: USER-DEFAULT saves the USER DEFAULT (root under the harness pin) even while the current
      *>            LC_COLLATE is Spanish; restoring LC_COLLATE from it gives the root order.
      *>   GR22   — `SET LOCALE USER-DEFAULT TO P2` sets the user default FROM a saved locale (SR25 allows identifier-10):
      *>            a later LC_COLLATE TO USER-DEFAULT gives the snapshot's Spanish collation.
      *>   HANDLED/NULL/ADDR — GR21: "The content of the pointer data item referenced by identifier-10 shall reference
      *>            saved locale information; otherwise, the EC-LOCALE-INVALID-PTR exception condition is set to exist
      *>            and the SET statement is unsuccessful." Table 13 (14.6.13.1.6) makes it FATAL; with checking on
      *>            (>>TURN) the USE declarative observes it and RESUME AT NEXT STATEMENT continues. Two invalid
      *>            pointers are tried: NULL, and an ADDRESS OF pointer (a data address is not saved locale
      *>            information). Each time the state is UNCHANGED (Spanish collation survives), as GR21 requires.
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       >>TURN EC-LOCALE-INVALID-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1SAVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X(2) VALUE "nz".
       01  B               PIC X(2) VALUE "ñu".
       01  VERDICT         PIC X.
       01  P1              USAGE POINTER.
       01  P2              USAGE POINTER.
       01  P3              USAGE POINTER.
       01  PNULL           USAGE POINTER.
       01  PADDR           USAGE POINTER.
       01  SOME-ITEM       PIC X(4) VALUE "data".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INVALID-PTR.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET P1 TO LOCALE LC_ALL
           SET LOCALE LC_COLLATE TO ES
           PERFORM CMP
           DISPLAY "SAVED=" VERDICT
           SET LOCALE LC_COLLATE TO P1
           PERFORM CMP
           DISPLAY "BACK=" VERDICT
           SET LOCALE LC_COLLATE TO ES
           SET P2 TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           SET LOCALE LC_COLLATE TO P2
           PERFORM CMP
           DISPLAY "PART=" VERDICT
           SET P3 TO LOCALE USER-DEFAULT
           SET LOCALE LC_COLLATE TO P3
           PERFORM CMP
           DISPLAY "UDSAVE=" VERDICT
           SET LOCALE USER-DEFAULT TO P2
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           PERFORM CMP
           DISPLAY "GR22=" VERDICT
           SET PNULL TO NULL
           SET LOCALE LC_COLLATE TO PNULL
           PERFORM CMP
           DISPLAY "NULL=" VERDICT
           SET PADDR TO ADDRESS OF SOME-ITEM
           SET LOCALE LC_ALL TO PADDR
           PERFORM CMP
           DISPLAY "ADDR=" VERDICT
           GOBACK.
       CMP.
           IF A < B MOVE "<" TO VERDICT ELSE MOVE ">" TO VERDICT END-IF.
END PROGRAM PB64T1SAVE.
*>--- test
*> id: pb459_set_capacity_amount_guards
*> rules: [GR-14.9.39.4-29]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB459 - SET Format 14's amount guard (OCCURS DYNAMIC, a COBOL-2014 feature).
      *>
      *> ISO 14.9.39.4 GR29 - "If arithmetic-expression-4 does not evaluate to a nonnegative integer, the
      *> EC-BOUND-SUBSCRIPT exception condition is set to exist and the execution of the SET statement is
      *> unsuccessful." The test is on the AMOUNT, in all three of GR30's forms (TO / UP BY / DOWN BY compute
      *> the new capacity FROM it afterwards), and GR30's own minimum-capacity clamp cannot stand in for it:
      *> the clamp is the rule for a legal new capacity below the OCCURS minimum, and GR29 rejects the operand
      *> BEFORE any new capacity is computed. EC-BOUND-SUBSCRIPT is Fatal in Table 13, so the declarative runs
      *> and RESUME AT NEXT STATEMENT (14.9.33) keeps the run unit alive past it.
      *>
      *> Before PB459 the amount reached the runtime as a bare (long) narrowing with no test at all, and the
      *> only screen downstream was the minimum clamp - so a NEGATIVE amount DESTROYED every live occurrence
      *> (clamped to the minimum, 0) and a FRACTIONAL one silently truncated and shrank the table.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> CAP1  SET CAP TO 5: 5 is a nonnegative integer, GR30 a) makes it the new capacity => 0000000005.
      *> SUB=  SET CAP TO -3 violates GR29, so EC-BOUND-SUBSCRIPT is set to exist and the declarative reports
      *>       it (FUNCTION EXCEPTION-STATUS returns the name in a 31-character field, space-padded).
      *> CAP2  GR29's other consequent: "the execution of the SET statement is unsuccessful" - no new capacity
      *>       is computed, so the capacity is still 5 => 0000000005. (The pre-PB459 answer was 0.)
      *> SUB=  SET CAP TO 3.5 violates GR29 the same way - 3.5 is not an integer - and reports again.
      *> CAP3  unsuccessful again => 0000000005. (The pre-PB459 answer was 3.)
      *> CAP4  SET CAP DOWN BY 2: the AMOUNT 2 is a nonnegative integer, so GR29 is satisfied; GR30 c)
      *>       subtracts it from the current capacity => 0000000003. This line is the control proving the new
      *>       guard tests the amount and not the direction.
      *>
      *>   CAP1=0000000005
      *>   SUB=EC-BOUND-SUBSCRIPT
      *>   CAP2=0000000005
      *>   SUB=EC-BOUND-SUBSCRIPT
      *>   CAP3=0000000005
      *>   CAP4=0000000003
      *> (each status line padded to 31 characters)
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB459SETCAPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 D PIC 9(2) OCCURS DYNAMIC CAPACITY IN CAP.
       01 NEG PIC S9(4) VALUE -3.
       01 FRAC PIC 9V9 VALUE 3.5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HSUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       HSUB-P.
           DISPLAY "SUB=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET CAP TO 5.
           DISPLAY "CAP1=" CAP.
           SET CAP TO NEG.
           DISPLAY "CAP2=" CAP.
           SET CAP TO FRAC.
           DISPLAY "CAP3=" CAP.
           SET CAP DOWN BY 2.
           DISPLAY "CAP4=" CAP.
           GOBACK.
END PROGRAM PB459SETCAPG.
*>--- test
*> id: pb460_ec_bound_set
*> rules: [GR-14.9.39.4-30]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB460 - EC-BOUND-SET, the explicit-SET arm of a dynamic-capacity table's expected
      *> capacity, had NO raise site: FUNCTION EXCEPTION-STATUS stayed blank and a USE declarative never
      *> ran, while docs/CONFORMANCE.md marked Annex A.4.4 (whose item 1 names EC-BOUND-SET) Claimed.
      *> THE RULE: ISO 14.9.39.4 GR30 - "If the new capacity of the table exceeds the implementor's
      *> maximum capacity for this dynamic-capacity table, the EC-BOUND-TABLE-LIMIT exception condition is
      *> set to exist and the capacity of the table is unchanged; otherwise, if an expected maximum
      *> capacity is specified for the table and the new capacity of the table exceeds that expected
      *> maximum capacity, the EC-BOUND-SET exception condition is set to exist."
      *> (python scripts/spec/cite.py --check 14.9.39.4 "if an expected maximum capacity is specified for
      *> the table and the new capacity of the table exceeds that expected maximum capacity, the
      *> EC-BOUND-SET exception condition is set to exist" -> OK 14.9.39.4 30))
      *> EXPECTED, each line from the rules (the table is FROM 2 TO 6, so 6 is the expected capacity):
      *>  . GR30 a)/b)/c) compute the NEW capacity for TO / UP BY / DOWN BY; its minimum clamp makes
      *>    DOWN BY 100 give the minimum 2.
      *>  . The condition keys on the NEW capacity exceeding 6 - with NO first-crossing exemption (that is
      *>    8.5.1.9.6 GR1's, for IMPLICIT changes only) - so TO 9, UP BY 1 (9 -> 10) and DOWN BY 1
      *>    (10 -> 9) all raise, and TO 4, DOWN BY 5 (9 -> 4) and DOWN BY 100 (-> 2) do not.
      *>  . EC-BOUND-SET is nonfatal (14.6.13.1.6 Table 13), and GR30 does not leave the capacity
      *>    unchanged (contrast its first arm), so every capacity change is made: C2..C6.
      *>  . 14.6.13.1.4 3) - the enabled condition runs the applicable USE declarative (BS-DECL) and, it
      *>    completing normally, the statement finishes under its own rules. The declarative shows the
      *>    capacity BEFORE the change - docs/CONFORMANCE.md A.4.4 records that ordering (the raise
      *>    precedes the change, the shape of the implicit twin EC-BOUND-OVERFLOW).
      *>  . The last exception status persists until SET LAST EXCEPTION TO OFF (14.9.39 Format 13).
      >>TURN EC-BOUND-SET CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB460BSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 6.
       01 WS-A PIC 9(4) VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BS SECTION.
           USE AFTER EC EC-BOUND-SET.
       D-BS-P.
           DISPLAY "BS-DECL CAP=" WS-CAP.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-P.
           SET WS-CAP TO 4.
           DISPLAY "S1=" FUNCTION EXCEPTION-STATUS.
           DISPLAY "C1=" WS-CAP.
           SET WS-CAP TO WS-A.
           DISPLAY "S2=" FUNCTION EXCEPTION-STATUS.
           DISPLAY "C2=" WS-CAP.
           SET LAST EXCEPTION TO OFF.
           SET WS-CAP UP BY 1.
           DISPLAY "S3=" FUNCTION EXCEPTION-STATUS.
           DISPLAY "C3=" WS-CAP.
           SET LAST EXCEPTION TO OFF.
           SET WS-CAP DOWN BY 1.
           DISPLAY "S4=" FUNCTION EXCEPTION-STATUS.
           DISPLAY "C4=" WS-CAP.
           SET LAST EXCEPTION TO OFF.
           SET WS-CAP DOWN BY 5.
           DISPLAY "S5=" FUNCTION EXCEPTION-STATUS.
           DISPLAY "C5=" WS-CAP.
           SET WS-CAP DOWN BY 100.
           DISPLAY "S6=" FUNCTION EXCEPTION-STATUS.
           DISPLAY "C6=" WS-CAP.
           GOBACK.
END PROGRAM PB460BSET.
*>--- test
*> id: ec_flow_search_set_capacity
*> rules: [GR-14.9.39.4-31]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.4 GR31: "This statement shall not be executed during the execution of a SEARCH statement
      *> referring to the same table. If this rule is violated, the EC-FLOW-SEARCH exception condition is set to
      *> exist AND THE SET STATEMENT IS NOT EXECUTED." Table 13: Fatal, so the declarative runs and RESUME AT
      *> NEXT STATEMENT (§2023:14.9.33) keeps the run unit alive.
      *>
      *> The SET CAPACITY sits inside the SEARCH's own WHEN body, so it targets the table being searched. GR31
      *> names the lenient outcome outright, which is why checking-OFF returns having done nothing instead of
      *> terminating: the SET is simply not executed. CAP is displayed afterwards to prove exactly that — the
      *> capacity is unchanged whether or not the condition was raised. The check is on the VALUE, not on a
      *> DISPLAY of the register: an implicitly-defined CAPACITY register's picture is implementor-defined
      *> (§2023:13.18.38.3 SR30), so its rendering width is not a spec-derived expectation and must not be asserted.
      >>TURN EC-FLOW-SEARCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECFLOWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D.
          05 E PIC 9(2) OCCURS DYNAMIC CAPACITY IN CAP FROM 1 TO 8
             INDEXED BY IX.
       01 I   PIC 9(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-SEARCH.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET CAP TO 3.
           MOVE 7 TO E (1).
           SEARCH E
               WHEN E (1) = 7
                   SET CAP TO 6
           END-SEARCH.
           IF CAP = 3
               DISPLAY "CAP-UNCHANGED"
           ELSE
               DISPLAY "CAP-CHANGED"
           END-IF.
           GOBACK.
END PROGRAM ECFLOWS.
*>--- test
*> id: pb452-set-content-sign-required
*> rules: [GR-14.9.39.4-32]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.39.3 SR31 a): "If FARTHEST-FROM-ZERO is specified, and identifier-14 describes a
      *> signed numeric item for which the absolute value of the positive value farthest from zero is different
      *> from the absolute value of the negative value farthest from zero, the SIGN phrase shall be specified."
      *> A PIC S9(4) COMP-5 item owns its 2-byte container's whole two's-complement range (CONFORMANCE.md DOC-A.1-208),
      *> -32768 .. 32767, so |min| is not |max| and GR32 a)'s "the value farthest away from zero permitted by the
      *> specifications of identifier-14" names two different magnitudes. COBOL1939 (kb/Work PB452).
      *> The same statement WITH the phrase is legal and appears in 2014/pb452_set_content_numeric lines K and L.
      *> Rejected at 2014 and 2023 only because the format itself is a 2014 addition: below that the statement
      *> draws the introduction diagnostic COBOL0900 instead (constructs.json set-numeric-content-2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452SIGNREQUIRED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BINARY PIC S9(4) COMP-5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-BINARY TO FARTHEST-FROM-ZERO
           STOP RUN.
*>--- test
*> id: pb961-set-content-snan-below-2014
*> rules: [GR-14.9.39.4-35]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.39.2 Format 15 (SET CONTENT ... TO FLOAT-NOT-A-NUMBER-SIGNALING, 14.9.39.4 GR35) is a
      *> COBOL-2014 facility: the value words are 8.9-reserved from 2014 and Annex E records no SET change into
      *> 2023 beyond E.3.3, so below 2014 the statement is refused with the edition gate, COBOL0900 - as is
      *> its receiver: 14.9.39.3 SR32 confines identifier-14 to a STANDARD floating-point usage, and
      *> FLOAT-BINARY-32 (13.18.60.4 GR14) is itself 2014, so no legal pre-2014 receiver exists (a COMP-2 would
      *> draw SR32's COBOL1940 instead). The positive twin, which pins the stored signaling-NaN bits, is
      *> 2014/pb961_signaling_nan_binary32 (kb/Work PB961).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB961BELOW2014.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF D TO FLOAT-NOT-A-NUMBER-SIGNALING
           STOP RUN.
*>--- test
*> id: pb961_signaling_nan_binary32
*> rules: [GR-14.9.39.4-35, DOC-A.1-176]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.39.4 GR35 - SET CONTENT ... TO FLOAT-NOT-A-NUMBER-SIGNALING sets the item to "a
      *> canonical representation of a signaling NaN ... for the basic interchange format corresponding to the
      *> usage of identifier-14"; 14.9.25.4 GR6 c) - a MOVE between items of the same usage transfers the data
      *> "without change" (NOTE 3: NaN representations are preserved), endianness aside (kb/Work PB961).
      *> The payload is the documented Annex A.1 item 176 value (docs/CONFORMANCE.md DOC-A.1-176): binary32
      *> signaling = 0x7F800001 = 2139095041, with SIGN NEGATIVE 0xFF800001 = 4286578689; binary64 signaling =
      *> 0x7FF0000000000001 = 9218868437227405313; binary32 quiet = 0x7FC00000 = 2143289344. The bits are read
      *> back through a BINARY-LONG / BINARY-DOUBLE UNSIGNED REDEFINES of the float's own bytes, and every copy
      *> is also asked 8.8.4.4.4 GR3 k) FLOAT-NOT-A-NUMBER-SIGNALING, so no line can pass on a QUIET NaN:
      *> a binary32 -> binary64 widening sets the quiet bit (0x7FC00001 = 2143289345), which is the defect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB961SNAN32.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S   USAGE FLOAT-BINARY-32.
       01 T   USAGE FLOAT-BINARY-32.
       01 G1.
          05 W1 USAGE FLOAT-BINARY-32.
       01 G1X REDEFINES G1 USAGE BINARY-LONG UNSIGNED.
       01 G2.
          05 W2 USAGE FLOAT-BINARY-32.
       01 G2X REDEFINES G2 USAGE BINARY-LONG UNSIGNED.
       01 G3.
          05 W3 USAGE FLOAT-BINARY-32.
       01 G3X REDEFINES G3 USAGE BINARY-LONG UNSIGNED.
       01 G4.
          05 W4 USAGE FLOAT-BINARY-64.
       01 G4X REDEFINES G4 USAGE BINARY-DOUBLE UNSIGNED.
       01 L   USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       01 GA.
          05 FA USAGE FLOAT-BINARY-32.
          05 NA PIC X(2) VALUE "AB".
       01 GB.
          05 FB USAGE FLOAT-BINARY-32.
          05 NB PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
      *>   GR35 into a typed item, then a same-usage MOVE (GR6 c)) into a typed item and into a window.
           SET CONTENT OF S TO FLOAT-NOT-A-NUMBER-SIGNALING
           IF S IS FLOAT-NOT-A-NUMBER-SIGNALING
              DISPLAY "S-SNAN=Y" ELSE DISPLAY "S-SNAN=N" END-IF
           MOVE S TO T
           IF T IS FLOAT-NOT-A-NUMBER-SIGNALING
              DISPLAY "T-SNAN=Y" ELSE DISPLAY "T-SNAN=N" END-IF
           MOVE S TO W1
           DISPLAY "MOVE-TO-WINDOW=" G1X
      *>   GR35 straight into a window, positive then negative sign.
           SET CONTENT OF W2 TO FLOAT-NOT-A-NUMBER-SIGNALING
           DISPLAY "SET-WINDOW=" G2X
           SET CONTENT OF W3 TO FLOAT-NOT-A-NUMBER-SIGNALING
               SIGN NEGATIVE
           DISPLAY "SET-WINDOW-NEG=" G3X
      *>   A window back into a typed item, and a whole-group copy.
           MOVE W2 TO T
           IF T IS FLOAT-NOT-A-NUMBER-SIGNALING
              DISPLAY "WINDOW-TO-T-SNAN=Y" ELSE DISPLAY "WINDOW-TO-T-SNAN=N" END-IF
           MOVE G2 TO G3
           DISPLAY "GROUP-MOVE=" G3X
      *>   A group move of a record whose float member is not windowed (the group image codec's lanes).
           MOVE S TO FA
           MOVE GA TO GB
           IF FB IS FLOAT-NOT-A-NUMBER-SIGNALING
              DISPLAY "RECORD-MOVE-SNAN=Y" ELSE DISPLAY "RECORD-MOVE-SNAN=N" END-IF
      *>   GR6 c)'s endianness clause: a different byte order, no other change.
           MOVE S TO L
           IF L IS FLOAT-NOT-A-NUMBER-SIGNALING
              DISPLAY "L-SNAN=Y" ELSE DISPLAY "L-SNAN=N" END-IF
      *>   GR34 is still quiet, and the binary64 lane is unchanged.
           SET CONTENT OF W1 TO FLOAT-NOT-A-NUMBER
           DISPLAY "QUIET-WINDOW=" G1X
           SET CONTENT OF W4 TO FLOAT-NOT-A-NUMBER-SIGNALING
           DISPLAY "SET-WINDOW-64=" G4X
           GOBACK.
END PROGRAM PB961SNAN32.
*>--- test
*> id: pb452_set_content_smallest_2023
*> rules: [GR-14.9.39.4-36]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 Annex D.32, third equivalence - "The statements  SET numeric-item TO NEAREST-TO-ZERO
      *> IN-ARITHMETIC-RANGE  and  MOVE SMALLEST-ALGEBRAIC (numeric-item) TO numeric-item  may be used to set the
      *> minimum nonzero value permitted for any numeric or numeric-edited item." kb/Work PB452.
      *>
      *> This is the 2023 half of the D.32 assertion: SET format 15 is a COBOL-2014 addition and the
      *> SMALLEST-ALGEBRAIC function a COBOL-2023 one, so the two can only be compared at 2023. The other two
      *> equivalences (FARTHEST-FROM-ZERO against HIGHEST-ALGEBRAIC, and with SIGN NEGATIVE against
      *> LOWEST-ALGEBRAIC) are asserted at the introducing edition in 2014/pb452_set_content_numeric.
      *>
      *> Expected values, computed from the descriptions rather than from a run (14.9.39.4 GR36 a / 15.83.4 r2 -
      *> the nonzero value nearest to zero is one unit in the last digit position, 10 to the minus scale):
      *>   S9(4)V99 -> 0.01, printed "+000001" through a LEADING SEPARATE sign (13.18.52.4 GR6 b pins '+'/'-').
      *>   S9(5)    -> 1,    printed "+00001".
      *> Under the default NATIVE arithmetic the intermediate is binary64, whose own nearest-to-zero magnitude is
      *> 4.94E-324; GR36 b takes whichever is FARTHER from zero, so each item's own value stands and the
      *> IN-ARITHMETIC-RANGE phrase changes nothing for a fixed-point receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452SETCONTENTSMALL23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SCALED PIC S9(4)V99 SIGN IS LEADING SEPARATE.
       01 WS-WHOLE  PIC S9(5)    SIGN IS LEADING SEPARATE.
       01 WS-FOLD   PIC S9(4)V99 SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-SCALED WS-WHOLE TO NEAREST-TO-ZERO
                IN-ARITHMETIC-RANGE
           DISPLAY "A:" WS-SCALED
           DISPLAY "B:" WS-WHOLE
           MOVE FUNCTION SMALLEST-ALGEBRAIC(WS-FOLD) TO WS-FOLD
           IF WS-SCALED = WS-FOLD
               DISPLAY "C:SAME"
           ELSE
               DISPLAY "C:DIFF"
           END-IF
           GOBACK.
END PROGRAM PB452SETCONTENTSMALL23.
*>--- test
*> id: pb464-set-size-fraction-below-2023
*> rules: [GR-14.9.39.4-37]
*> portable: unverified
*>---
      *> kb/Work PB464 - SET [SIZE OF] data-name-3 TO arithmetic-expression-5 (ISO 14.9.39 Format 16) is a
      *> COBOL-2023 introduction, so the non-integer truncation of GR37 (2023/pb464_set_size_fraction_truncates)
      *> has no statement to govern below it: the statement is refused with the edition-band COBOL0900. The
      *> DYNAMIC LENGTH declaration is legal at 2014 and takes the same code at 85 and 2002, as in
      *> pb463-set-size-below-2023, so all three editions are named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB464N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X DYNAMIC LENGTH.
       01 WS-A PIC 9V9 VALUE 2.7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-D
           SET SIZE OF WS-D TO WS-A
           DISPLAY WS-D
           STOP RUN.
*>--- test
*> id: pb464_set_size_fraction_truncates
*> rules: [GR-14.9.39.4-37]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB464 - SET [SIZE OF] data-name-3 TO arithmetic-expression-5 (ISO 14.9.39 Format 16, COBOL-2023)
      *> with a nonnegative amount that is NOT an integer.
      *> ISO 14.9.39.4 GR37 second sentence: "If arithmetic-expression-5 evaluates to a number that is not an
      *> integer, the result of arithmetic-expression-5 is truncated to the nearest integer." The sentence pairs
      *> "truncated" with "nearest" and so reads two ways: toward zero (2.7 gives 2) or to the closer integer
      *> (2.7 gives 3). DETERMINATION: toward zero. The standard's own vocabulary settles it: "truncation" is a
      *> named rounding mode (14.7.4.3 GR2: no ROUNDED phrase is as if ROUNDED MODE IS TRUNCATION), and the
      *> standard defines that mode with the same idiom ("rounded to the nearest value nearer to zero",
      *> 14.7.4.3 GR10; 11.9.11.2 GR2 e). docs/CONFORMANCE.md section 7 carries the determination.
      *> The fraction is discarded and nothing else happens: no exception condition is set (the amount is
      *> nonnegative, GR37's first sentence, and within the maximum size, GR38), so EXCEPTION-STATUS stays 31 spaces.
      *> The fractional negative case (GR37 first sentence) is 2023/ec_storage_not_avail's, not this one's.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES AND NOT FROM A RUN (each line: amount, length, content):
      *> 2.7 LEN=02 [AB]      toward zero gives 2 (nearest-integer rounding would give 3).
      *> 2.2 LEN=02 [AB]      toward zero gives 2 (both readings agree).
      *> 2.5 LEN=02 [AB]      toward zero gives 2 (a half is where round-half-away would give 3).
      *> 0.9 LEN=00 []        the fraction alone is discarded: length 0, and NO exception (it is nonnegative).
      *> 8.9 LEN=08 [ABCDEFGH] below the maximum size 9 once truncated, so no clamp and no exception.
      *> GROW LEN=04 [AB  ]   4.9 grows "AB" to 4 positions, the added positions spaces (GR39).
      *> EXACT LEN=02 [AB]   2.99999999999999999: the amount is read as the exact decimal it is: truncated it is 2, and
      *>                      the binary64 nearest it (3.0) is not the evaluated value.
      *> 9.5 LEN=09 [ABCDEFGHI] EC[EC-STORAGE-NOT-AVAIL]  GR38 asks "evaluates to a number greater than the
      *>                      maximum size" of the EVALUATED value, as GR37's sign test does (a fractional -0.5
      *>                      raises): 9.5 is greater than 9, so the length is the maximum and the condition is set.
      *>                      It comes last because the condition, once set, stays in EXCEPTION-STATUS.
       >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB464TRUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D    PIC X DYNAMIC LENGTH LIMIT IS 9.
       01 WS-A    PIC 9V9 VALUE 2.7.
       01 WS-B    PIC 9V9 VALUE 2.2.
       01 WS-H    PIC 9V9 VALUE 2.5.
       01 WS-Z    PIC 9V9 VALUE 0.9.
       01 WS-E    PIC 9V9 VALUE 8.9.
       01 WS-G    PIC 9V9 VALUE 4.9.
       01 WS-P    PIC 9V9(17) VALUE 2.99999999999999999.
       01 WS-M    PIC 9V9 VALUE 9.5.
       01 WS-N    PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHI" TO WS-D.
           SET SIZE OF WS-D TO WS-A.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "2.7 LEN=" WS-N " [" WS-D "] EC[" FUNCTION EXCEPTION-STATUS "]".
           MOVE "ABCDEFGHI" TO WS-D.
           SET SIZE OF WS-D TO WS-B.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "2.2 LEN=" WS-N " [" WS-D "] EC[" FUNCTION EXCEPTION-STATUS "]".
           MOVE "ABCDEFGHI" TO WS-D.
           SET SIZE OF WS-D TO WS-H.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "2.5 LEN=" WS-N " [" WS-D "] EC[" FUNCTION EXCEPTION-STATUS "]".
           MOVE "ABCDEFGHI" TO WS-D.
           SET SIZE OF WS-D TO WS-Z.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "0.9 LEN=" WS-N " [" WS-D "] EC[" FUNCTION EXCEPTION-STATUS "]".
           MOVE "ABCDEFGHI" TO WS-D.
           SET SIZE OF WS-D TO WS-E.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "8.9 LEN=" WS-N " [" WS-D "] EC[" FUNCTION EXCEPTION-STATUS "]".
           MOVE "AB" TO WS-D.
           SET SIZE OF WS-D TO WS-G.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "GROW LEN=" WS-N " [" WS-D "] EC[" FUNCTION EXCEPTION-STATUS "]".
           MOVE "ABCDEFGHI" TO WS-D.
           SET SIZE OF WS-D TO WS-P.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "EXACT LEN=" WS-N " [" WS-D "] EC[" FUNCTION EXCEPTION-STATUS "]".
           MOVE "ABCDEFGHI" TO WS-D.
           SET SIZE OF WS-D TO WS-M.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "9.5 LEN=" WS-N " [" WS-D "] EC[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
END PROGRAM PB464TRUNC.
