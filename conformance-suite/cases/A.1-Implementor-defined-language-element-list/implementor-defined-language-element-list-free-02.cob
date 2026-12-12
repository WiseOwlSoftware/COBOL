*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: doc_a1_17_call_other_effects_2002
*> rules: [DOC-A.1-17]
*> accept: [2002, 2014]
*> portable: unverified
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
           GOBACK.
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
*>--- test
*> id: pb69_native_power_past_the_carrier
*> rules: [DOC-A.1-179]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB69 / PB4569 - a native integer power consumed as a VALUE (an argument, a comparison operand, an
      *> arithmetic operand). 8.8.1.3 makes native arithmetic implementor-defined and requires the technique to
      *> be specified (cite.py: OK 8.8.1.3); CLAUDE.md rule 1 sends the choice to GnuCOBOL, whose run-time power
      *> is an exact mpz_pow_ui, and the owner decided on 2026-11-04 that the integer base is exact too
      *> (docs/CONFORMANCE.md DOC-A.1-123): an integer power is EXACT while its value fits the 256-bit wide form
      *> (77 digits), whichever of the Int128 carrier it leaves, and past it the SDIDI's 34-digit round-to-odd
      *> value. The former determination (owner decision 2026-08-03) kept a binary64 approximation past the
      *> Int128 carrier. PB69: one arm for a literal and a data-item exponent, no saturated sentinel anywhere.
      *> 15.4.1: under native arithmetic a function's returned value is "an implementor-defined approximation of
      *> the value of that expression" - a function of the OPERAND, which the Int128.MaxValue sentinel was not
      *> (A**3 and A**4 answered the SAME MOD).
      *> A = 999999999999999 (15 digits), B = 1000000007; the expected values are Python integers.
      *> T2/T4/T11: A**2 (30 digits) fits: MOD = 13657001 for the literal AND the data-item exponent,
      *>   MOD(A**2 * 3, B) = 40971003.
      *> T5/T6: A**4 > A**3 is TRUE and A**3 = A**4 is FALSE - two powers of different magnitude (before PB69
      *>   both saturated to the same sentinel: FALSE / TRUE).
      *> T7: COMPUTE R31 = A**2 exact; T8: A**3 (45 digits) into a 31-digit receiver is a SIZE ERROR (the checked
      *>   store); T9: A**3 - A**3 = 0; T10: A**3 / A**2 * 1 = A = 999999999999999, the NESTED quotient
      *>   truncated at the working scale on the exact wide form (DOC-A.1-123) - before PB69 the sentinel gave
      *>   170141183, before PB4569 the binary64 power gave 999999999999998.
      *> T1/T3: MOD(A**3, B) - the SAME value for both spellings, and the TRUE one: A**3 =
      *>   999999999999997000000000000002999999999999999 (45 digits) is exact on the wide form, and 15.64.4 1)
      *>   over it is 980012199. Before PB4569 the argument was the binary64 power's shortest decimal,
      *>   9.99999999999997E44, whose residue is 1012193 (before PB69: 639816141 from the sentinel and
      *>   966729007 from the Dec arm's modular landing).
      *> X and Y are UNSIGNED: A ** X is MOD's argument-1, which §2023:15.3 type 6 requires to ALWAYS result in
      *> an integer, and a signed exponent item can be negative (kb/Work PB5208 refuses A ** X over a signed X).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB69NATIVEPOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(18) VALUE 999999999999999.
       01 B PIC S9(18) VALUE 1000000007.
       01 X PIC 9(4) VALUE 3.
       01 Y PIC 9(4) VALUE 2.
       01 R18 PIC S9(18).
       01 R31 PIC S9(31).
       PROCEDURE DIVISION.
           COMPUTE R18 = FUNCTION MOD(A ** 3, B)  DISPLAY "T1 MOD(A**3,B)=" R18
           COMPUTE R18 = FUNCTION MOD(A ** 2, B)  DISPLAY "T2 MOD(A**2,B)=" R18
           COMPUTE R18 = FUNCTION MOD(A ** X, B)  DISPLAY "T3 MOD(A**X,B)=" R18
           COMPUTE R18 = FUNCTION MOD(A ** Y, B)  DISPLAY "T4 MOD(A**Y,B)=" R18
           IF A ** 4 > A ** 3 DISPLAY "T5 A**4>A**3: TRUE" ELSE DISPLAY "T5 A**4>A**3: FALSE" END-IF
           IF A ** 3 = A ** 4 DISPLAY "T6 A**3=A**4: TRUE" ELSE DISPLAY "T6 A**3=A**4: FALSE" END-IF
           COMPUTE R31 = A ** 2 DISPLAY "T7 A**2=" R31
           COMPUTE R31 = A ** 3 ON SIZE ERROR DISPLAY "T8 A**3 SIZE ERROR" NOT ON SIZE ERROR DISPLAY "T8 A**3=" R31 END-COMPUTE
           COMPUTE R31 = A ** 3 - A ** 3 ON SIZE ERROR DISPLAY "T9 SIZE ERROR" NOT ON SIZE ERROR DISPLAY "T9 A**3-A**3=" R31 END-COMPUTE
           COMPUTE R31 = A ** 3 / A ** 2 * 1 ON SIZE ERROR DISPLAY "T10 SIZE ERROR" NOT ON SIZE ERROR DISPLAY "T10 A**3/A**2*1=" R31 END-COMPUTE
           COMPUTE R18 = FUNCTION MOD(A ** 2 * 3, B) DISPLAY "T11 MOD(A**2*3,B)=" R18
           GOBACK.
       END PROGRAM PB69NATIVEPOW.
*>--- test
*> id: l1c32-system-name-all-digits
*> rules: [DOC-A.1-198]
*> portable: unverified
*>---
      *> ISO §2023:A.1 198) / §2023:8.3.2.3.1 — documented restriction: an all-digit system-name
      *>
      *> §2023:8.3.2.3.1: "The implementor may define rules for the formation of a system-name
      *> that add restrictions to the rules for formation of a COBOL word."
      *>   cite.py: OK  §2023:8.3.2.3.1   (General)
      *>   cite.py: OK  §2023:A.1 198)  (Implementor-defined language element list)
      *> docs/CONFORMANCE.md#DOC-A.1-198 documents ONE added restriction: "a system-name
      *> shall not consist of digits only, because such a character-string is always read
      *> as an integer literal (`OBJECT-COMPUTER. 12345.` is refused at the literal as the
      *> computer-name it cannot be, `COBOL7654`)".
      *> `12345` is otherwise a legal COBOL word (§2023:8.3.2.1: digits allowed, no hyphen at
      *> either end; the letter requirement of §2023:8.3.2.2 binds user-defined words only), so
      *> this documented restriction is the only reason to reject. The companion positive
      *> l1c32_system_name_formation shows `1-2` and `123ABC` accepted. The diagnostic is
      *> the refusal of a run written where the computer-name stands, which is exactly what the
      *> documentation names: since kb/Work PB3390 the error production of a list that no
      *> level-number follows opens at an unsigned integer, so the literal is the refused run,
      *> and since kb/Work PB5920 it is refused as the computer-name it is (COBOL7654), not as a
      *> clause of the paragraph (COBOL1970, which kb/Work PB3373 and PB3390 had made of it;
      *> before that it was COBOL0308, "a data-name is expected").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C32I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X-1.
       OBJECT-COMPUTER. 12345.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE".
           STOP RUN.
*>--- test
*> id: pb1522_replace_before_parameterized_expansion
*> rules: [DOC-A.1-201]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1522 -- the ORDER of the REPLACE statement and the expansion of a parameterized class.
      *> ISO 7.1: "The manner and time of expansion of parameterized classes and parameterized interfaces is
      *> defined by the implementor, except that it occurs after the text manipulation stage of processing."
      *> ISO 7.2.1 Step 3: "The conditionally-processed compilation group is read and the replacing actions of
      *> REPLACE statements are applied in order."  So a REPLACE rewrites the text of a parameterized
      *> definition BEFORE it is expanded, and it never sees the text an expansion produces.  WiseOwl COBOL
      *> documents the same in docs/CONFORMANCE.md section 7 (DOC-A.1-201).
      *>
      *> The program makes one REPLACE active over the parameterized class PB1522HOLD and cancels it (REPLACE OFF,
      *> 7.2.4.4 GR7 d)) before the program that expands the class:
      *>     REPLACE ==USAGE OBJECT REFERENCE PB1522BOX== BY ==USAGE OBJECT REFERENCE PB1522TXT==.
      *> That pseudo-text-1 occurs in the definition's SOURCE text exactly once (the item FIXED), and a second
      *> time ONLY in the text the expansion produces (the items ITEM and X are written USAGE OBJECT REFERENCE
      *> ELEM; the actual parameter PB1522BOX replaces ELEM at expansion, 12.3.8.4 GR5).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES -- NOT FROM A RUN:
      *>
      *> 1. HB "PUT" USING B, then "SHOW-IT".  X and ITEM are typed ELEM in the source, so the REPLACE leaves
      *>    them alone (it finds no PB1522BOX there) and the expansion makes them PB1522BOX.  B holds a
      *>    PB1522BOX object whose V is 42, so SHOW-IT invokes PB1522BOX's SHOW:                  BOX 042
      *>    DISCRIMINATOR: a REPLACE applied AFTER expansion would find USAGE OBJECT REFERENCE PB1522BOX in
      *>    ITEM and X and retype them PB1522TXT, and INVOKE HB "PUT" USING B would then pass a PB1522BOX
      *>    object to a PB1522TXT formal and be refused (9.3.6 match rules) -- the program would not compile.
      *>
      *> 2. HB "SETFIX" USING T, then "SHOW-FIX".  FIXED is written USAGE OBJECT REFERENCE PB1522BOX in the
      *>    source, the REPLACE is active there, so the stage-3 text of the definition is USAGE OBJECT
      *>    REFERENCE PB1522TXT, and the expansion compiles that text.  SET FIXED TO Y (Y is a PB1522TXT
      *>    reference) is then a conforming SET (14.9.39.3 SR12 a) 2.), and FIXED holds T, a PB1522TXT object,
      *>    so SHOW-FIX invokes PB1522TXT's SHOW:                                                  TXT
      *>    DISCRIMINATOR: an expansion that took the definition's text from BEFORE the REPLACE would leave
      *>    FIXED typed PB1522BOX and SET FIXED TO Y would be refused (a PB1522TXT sender into a PB1522BOX
      *>    receiver names an unrelated class).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1522BOX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NUM PIC 9(3).
       PROCEDURE DIVISION USING NUM.
           MOVE NUM TO V.
       END METHOD SETV.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "BOX " V.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1522BOX.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1522TXT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "TXT".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1522TXT.

       REPLACE ==USAGE OBJECT REFERENCE PB1522BOX== BY ==USAGE OBJECT REFERENCE PB1522TXT==.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1522HOLD INHERITS FROM BASE USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ELEM
           CLASS PB1522BOX
           CLASS PB1522TXT.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE ELEM.
       01 FIXED USAGE OBJECT REFERENCE PB1522BOX.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION USING X.
           SET ITEM TO X.
       END METHOD PUT.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           INVOKE ITEM "SHOW".
       END METHOD SHOW-IT.
       METHOD-ID. SETFIX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Y USAGE OBJECT REFERENCE PB1522TXT.
       PROCEDURE DIVISION USING Y.
           SET FIXED TO Y.
       END METHOD SETFIX.
       METHOD-ID. SHOW-FIX.
       PROCEDURE DIVISION.
           INVOKE FIXED "SHOW".
       END METHOD SHOW-FIX.
       END OBJECT.
       END CLASS PB1522HOLD.
       REPLACE OFF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1522M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1522BOX
           CLASS PB1522TXT
           CLASS PB1522HOLD
           CLASS PB1522HOLD-BOX EXPANDS PB1522HOLD USING PB1522BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B  USAGE OBJECT REFERENCE PB1522BOX.
       01 T  USAGE OBJECT REFERENCE PB1522TXT.
       01 HB USAGE OBJECT REFERENCE PB1522HOLD-BOX.
       PROCEDURE DIVISION.
           INVOKE PB1522BOX "NEW" RETURNING B.
           INVOKE B "SETV" USING 42.
           INVOKE PB1522TXT "NEW" RETURNING T.
           INVOKE PB1522HOLD-BOX "NEW" RETURNING HB.
           INVOKE HB "PUT" USING B.
           INVOKE HB "SHOW-IT".
           INVOKE HB "SETFIX" USING T.
           INVOKE HB "SHOW-FIX".
           GOBACK.
       END PROGRAM PB1522M.
*>--- test
*> id: l1_time_fraction_max_digits
*> rules: [DOC-A.1-202]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.3.3.2 — common time formats with fractional seconds: the implementor-defined
      *> MAXIMUM number of digit positions in the decimal fraction of the seconds subfield, and
      *> the standard's floor on it (Annex A.1 item 202; docs/CONFORMANCE.md DOC-A.1-202).
      *>
      *> THE RULE. §2023:15.3.3.2: "The implementor defines the maximum number of digit positions
      *> that may be specified in the decimal fraction portion of the seconds subfield of a time
      *> format; that maximum shall be greater than or equal to nine." The same clause fixes the
      *> two shapes measured here: an EXTENDED format with fractional seconds is "two lowercase
      *> 'h' characters ... a colon character ... two lowercase 'm' ... a colon ... two lowercase
      *> 's' ... a decimal separator; and at least one lowercase 's' character representing a
      *> digit in the decimal fraction portion", and for it "The two colon characters and the
      *> decimal separator appear in the data"; a BASIC format with fractional seconds carries
      *> the same fraction but "The decimal separator does not appear in the data associated with
      *> a basic common time format with fractional seconds representation". A period is the
      *> separator because DECIMAL-POINT IS COMMA is not specified.
      *>
      *> §2023:15.41.3 AR2 requires argument-1 of FORMATTED-TIME to BE a time format, and r3 makes
      *> argument-2 "a value in standard numeric time form" — seconds past midnight. 45296.5 is
      *> 12*3600 + 34*60 + 56 = 45296 seconds plus half a second, i.e. 12:34:56.5, and
      *> §2023:15.41.4 RV1 returns "a representation of the standard numeric time contained in
      *> argument-2 according to the format in argument-1" — the fraction rendered at the
      *> format's own width, zero-filled to the right, which is what makes every line below a
      *> derivation rather than an observation.
      *>
      *> F1  - the MINIMUM fraction the clause admits: one 's'. The 10-character extended shape.
      *> F9  - THE STANDARD'S FLOOR. "that maximum shall be greater than or equal to nine" makes
      *>       a nine-digit fraction a format that EVERY conforming implementor must accept, so
      *>       this leg is not about our determination at all: it is the conformance obligation.
      *> F18 - OUR determination, which is 18. Accepting 18 is what the documented maximum
      *>       claims; the paired negative golden conformance:cases/_unassigned/l1-time-fraction-past-max
      *>       shows 19 REJECTED, and the two together pin the maximum at exactly 18 — which
      *>       satisfies §2023:15.3.3.2 because 18 >= 9.
      *> B9  - the BASIC shape at the same nine digits, where the separator is in the FORMAT and
      *>       not in the DATA: 15 characters against F9's 18. Without this leg a renderer that
      *>       emitted the separator everywhere would still pass.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TFR01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEC  PIC 9(5)V9(9) VALUE 45296.5.
       01 R1   PIC X(10).
       01 R9   PIC X(18).
       01 R18  PIC X(27).
       01 RB9  PIC X(15).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss.s", SEC) TO R1
           DISPLAY "F1=[" R1 "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss.sssssssss", SEC) TO R9
           DISPLAY "F9=[" R9 "]"
           MOVE FUNCTION FORMATTED-TIME
               ("hh:mm:ss.ssssssssssssssssss", SEC) TO R18
           DISPLAY "F18=[" R18 "]"
           MOVE FUNCTION FORMATTED-TIME("hhmmss.sssssssss", SEC) TO RB9
           DISPLAY "B9=[" RB9 "]"
           GOBACK.
END PROGRAM L1TFR01.
*>--- test
*> id: pb728_level88_group_usage_collating
*> rules: [DOC-A.1-203]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 13.18.29.4 GR2b - "a national group is treated as though
      *> it were an elementary data item of usage national and class and
      *> category national" - and GR1b, its bit-group twin.  8.8.4.5.3
      *> GR2 makes a condition-name test compare "by the rules ...
      *> specified for relation conditions", so 8.8.4.2.9 orders a
      *> national conditional variable under the NATIONAL program
      *> collating sequence and 8.8.4.2.8 compares a boolean one by
      *> value with boolean-zero extension - never the alphanumeric one.
      *> 14.7.8 GR2 - "When the range of values is defined by
      *> alphanumeric or national literals, the range of values depends
      *> on the collating sequence used for evaluation of the range" -
      *> makes the THROUGH leg decide on the sequence, not merely carry
      *> it.  kb/Work PB728: the level-88 renderer read the item's own
      *> PICTURE instead of its OPERAND picture, and a GROUP has none,
      *> so a GROUP-USAGE NATIONAL conditional variable was weighed by
      *> the ALPHANUMERIC sequence over a national image while the
      *> identical elementary 88 was weighed correctly.
      *>
      *> The two alphabets are declared with OPPOSITE orders so no leg
      *> can pass for the wrong reason (12.3.6.4 GR9/GR10 install both;
      *> 12.3.7.4 GR7 puts every unlisted character above both blocks).
      *>   REV-AN  "CBA"   -> alphanumeric  C(0) < B(1) < A(2)
      *>   REV-NAT N"ABC"  -> national      A(0) < B(1) < C(2)
      *>
      *> Every expected value is DERIVED, not measured.
      *>  V01 THE DISCRIMINATOR.  GN is a national GROUP holding N"CCC";
      *>      its 88 range is N"AAA" THRU N"CCC".  Under REV-NAT that is
      *>      an ascending range whose upper bound GN equals -> Y.  Under
      *>      REV-AN the same two literals are INVERTED (A is 2, C is 0),
      *>      so the range is empty and the answer would be N.  Before
      *>      PB728/PB741 the compiler emitted __COLLATE here and
      *>      answered N.
      *>  V02 THE AGREEMENT THIS PAIR EXISTS TO ASSERT: the identical
      *>      bounds written as a RELATION over a national ELEMENTARY
      *>      item holding N"CCC".  8.8.4.5.3 GR2 says the two are the
      *>      same comparison, so they must answer alike -> Y.
      *>  V03 THE OVER-FIX GUARD.  An ordinary ALPHANUMERIC group must
      *>      stay on the ALPHANUMERIC sequence (8.8.4.2.1 - "an
      *>      alphanumeric group item shall be treated as an elementary
      *>      alphanumeric data item").  AG holds "CCC" and its range is
      *>      "CCC" THRU "AAA", which ASCENDS under REV-AN (C < B < A)
      *>      -> Y.  Under the national REV-NAT ("ABC") it would be
      *>      inverted, which 13.18.63.3 SR26 b) refuses at compile
      *>      time for a known sequence (COBOL2961, kb/Work PB552) -
      *>      so a fix that moved this group to the national sequence
      *>      would not compile.  (The range was "AAA" THRU "CCC",
      *>      inverted under REV-AN, before SR26 was enforced.)
      *>  V04 the alphanumeric ELEMENTARY twin of V03 -> Y.
      *>  V05 the BOOLEAN group: 8.8.4.2.8 compares boolean values
      *>      "regardless of their usage" and rule 2 extends the shorter
      *>      operand "on the right by sufficient boolean zeros", so no
      *>      collating sequence applies at all and B"101" equals
      *>      B"101" -> Y.  A no-regression guard for the pad arm: it is
      *>      TRUE under any sequence, and its value is the EMITTED
      *>      form (pad '0', no collate argument).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB728G88.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XCOMP PROGRAM COLLATING SEQUENCE IS REV-AN
           REV-NAT.
       SPECIAL-NAMES.
           ALPHABET REV-AN IS "CBA"
           ALPHABET REV-NAT FOR NATIONAL IS N"ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GN GROUP-USAGE NATIONAL.
          88 GN-IN-RANGE VALUE N"AAA" THRU N"CCC".
          05 GN-A PIC N(3).
       01 EN PIC N(3).
       01 AG.
          88 AG-IN-RANGE VALUE "CCC" THRU "AAA".
          05 AG-A PIC X(3).
       01 AE PIC X(3).
          88 AE-IN-RANGE VALUE "CCC" THRU "AAA".
       01 BG GROUP-USAGE BIT.
          88 BG-IS-101 VALUE B"101".
          05 BG-A PIC 1(3) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"CCC" TO GN-A
           MOVE N"CCC" TO EN
           MOVE "CCC" TO AG-A
           MOVE "CCC" TO AE
           MOVE B"101" TO BG-A
           IF GN-IN-RANGE
              DISPLAY "V01=Y" ELSE DISPLAY "V01=N" END-IF
           IF EN >= N"AAA" AND EN <= N"CCC"
              DISPLAY "V02=Y" ELSE DISPLAY "V02=N" END-IF
           IF AG-IN-RANGE
              DISPLAY "V03=Y" ELSE DISPLAY "V03=N" END-IF
           IF AE-IN-RANGE
              DISPLAY "V04=Y" ELSE DISPLAY "V04=N" END-IF
           IF BG-IS-101
              DISPLAY "V05=Y" ELSE DISPLAY "V05=N" END-IF
           GOBACK.
END PROGRAM PB728G88.
*>--- test
*> id: l1_usage_fixed_width_lengths
*> rules: [DOC-A.1-207]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 GR13 + GR21 — USAGE BINARY-SHORT / BINARY-LONG / BINARY-DOUBLE and
      *> FLOAT-SHORT / FLOAT-LONG / FLOAT-EXTENDED: representation and length of the data item
      *> (Annex A.1 item 207; docs/CONFORMANCE.md DOC-A.1-207).
      *>
      *> THE RULES.
      *>   GR21: "The representation and length of a data item described with USAGE
      *>         BINARY-CHAR, BINARY-SHORT, BINARY-LONG, BINARY-DOUBLE, FLOAT-SHORT,
      *>         FLOAT-LONG, or FLOAT-EXTENDED is implementor-defined. The length and
      *>         alignment of a data item described with the SIGNED phrase shall be the same
      *>         as the length and alignment of a data item described with the UNSIGNED
      *>         phrase."
      *>   GR13: "The usages float-short, float-long and float-extended define signed numeric
      *>         data items ... The size and permitted range of values for these fields is
      *>         defined by the implementor. Any value that may be held in a data item of
      *>         usage float-short shall also be expressible in a data item of usage
      *>         float-long. Any value that may be held in a data item of usage float-long
      *>         shall also be expressible in a data item of usage float-extended."
      *>
      *> LEN - GR21's SECOND sentence is NOT implementor latitude, it is a requirement, and it
      *>     is the only part of this row a length table can get wrong silently: the eight
      *>     probes are the four fixed-width binary usages x SIGNED / UNSIGNED, and the pairs
      *>     shall be EQUAL. The values 1 / 2 / 4 / 8 are the implementor determination (the
      *>     C-family interchange widths, which is also what GR12's minimum ranges are sized
      *>     for: BINARY-CHAR must reach 255 unsigned = 8 bits, BINARY-SHORT 65 535 = 16 bits,
      *>     BINARY-LONG 2**32-1 = 32 bits, BINARY-DOUBLE 2**64-1 = 64 bits, so no NARROWER
      *>     width is admissible and these are the minimum widths GR12 leaves open).
      *> FLEN - the FLOAT determination: FLOAT-SHORT is IEEE 754 binary32 (4 bytes),
      *>     FLOAT-LONG and FLOAT-EXTENDED are both binary64 (8 bytes). GR13 constrains this
      *>     only by NESTING, which the equal-width choice satisfies trivially — see SL / LE.
      *> SL - GR13's first nesting sentence, probed at the binary32 integer boundary
      *>     (§2023:13.18.60.4 NOTE 1: "The largest positive integer value with a nonzero trailing
      *>     digit that can be represented [in binary32] is +(2**24 - 1), or 16 777 213").
      *>     That value moved to FLOAT-LONG and compared back shall be EQUAL.
      *> LE - GR13's second nesting sentence, probed at the binary64 integer boundary (NOTE 2:
      *>     "+(2**53 -1), or 9 007 199 254 740 991"). Moved to FLOAT-EXTENDED and compared
      *>     back it shall be EQUAL — which is what forbids a FLOAT-EXTENDED narrower than
      *>     FLOAT-LONG. A binary32 FLOAT-EXTENDED answers NO here.
      *> BE - the REPRESENTATION half of GR21, for the float family: big-endian IEEE 754
      *>     interchange bytes. 1.5 in binary32 is sign 0, biased exponent 127 = X"7F",
      *>     significand 0.5 -> X"3FC00000"; most significant byte first the group image holds
      *>     X"3F" then X"C0". FUNCTION ORD is 1-based (§2023:15.70.1), so 63+1 = 64 and
      *>     192+1 = 193. A little-endian implementation answers "1 1" (X"00" X"00"). The
      *>     bytes are read through a group move to an alphanumeric item, which §2023:14.9.25.4 GR4
      *>     makes a byte transfer ("treated exactly as if it were an alphanumeric to
      *>     alphanumeric elementary move"). XF is X(5) = 4 (the FLOAT-SHORT leaf) + 1, so the
      *>     receiver size ALSO pins the float width independently of the BYTE-LENGTH fold.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1UFW01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BCS  USAGE BINARY-CHAR SIGNED.
       01 BCU  USAGE BINARY-CHAR UNSIGNED.
       01 BSS  USAGE BINARY-SHORT SIGNED.
       01 BSU  USAGE BINARY-SHORT UNSIGNED.
       01 BLS  USAGE BINARY-LONG SIGNED.
       01 BLU  USAGE BINARY-LONG UNSIGNED.
       01 BDS  USAGE BINARY-DOUBLE SIGNED.
       01 BDU  USAGE BINARY-DOUBLE UNSIGNED.
       01 FS   USAGE FLOAT-SHORT.
       01 FL   USAGE FLOAT-LONG.
       01 FE   USAGE FLOAT-EXTENDED.
       01 GF.
          05 GF-S USAGE FLOAT-SHORT VALUE 1.5.
          05 GF-P PIC X(1) VALUE "p".
       01 XF   PIC X(5).
       01 OK   PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "LEN=" FUNCTION BYTE-LENGTH(BCS)
               " " FUNCTION BYTE-LENGTH(BCU)
               " " FUNCTION BYTE-LENGTH(BSS)
               " " FUNCTION BYTE-LENGTH(BSU)
               " " FUNCTION BYTE-LENGTH(BLS)
               " " FUNCTION BYTE-LENGTH(BLU)
               " " FUNCTION BYTE-LENGTH(BDS)
               " " FUNCTION BYTE-LENGTH(BDU)
           DISPLAY "FLEN=" FUNCTION BYTE-LENGTH(FS)
               " " FUNCTION BYTE-LENGTH(FL)
               " " FUNCTION BYTE-LENGTH(FE)
           MOVE 16777213 TO FS
           MOVE FS TO FL
           MOVE "NO" TO OK
           IF FL = FS
               MOVE "YES" TO OK
           END-IF
           DISPLAY "SL=" OK
           MOVE 9007199254740991 TO FL
           MOVE FL TO FE
           MOVE "NO" TO OK
           IF FE = FL
               MOVE "YES" TO OK
           END-IF
           DISPLAY "LE=" OK
           MOVE GF TO XF
           DISPLAY "BE=" FUNCTION ORD(XF(1:1))
               " " FUNCTION ORD(XF(2:1))
           GOBACK.
END PROGRAM L1UFW01.
*>--- test
*> id: pb1527-string-object-reference-group
*> rules: [DOC-A.1-214]
*> portable: unverified
*>---
      *> ISO 14.9.43.3 SR1 (kb/Work PB1527): "all identifiers, except identifier-4, shall be described implicitly or
      *> explicitly as usage display or national." 8.5.2.1 gives only an ALPHANUMERIC group item the usage of display;
      *> the class and category of a strongly-typed group are its type-name, so its usage is read off its elementary
      *> items, and a USAGE OBJECT REFERENCE leaf is neither display nor national. The program used to compile and
      *> abort at run time in the Tier-C whole-group island; it is refused at bind (COBOL1626). A group holding a
      *> pointer or object reference is legal only inside a STRONG type (13.18.60.3 SR14), so this is the one shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1527NSTR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1527NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 A PIC X(3).
          05 R USAGE OBJECT REFERENCE PB1527NC.
       01 G TYPE TG.
       01 XX PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           STRING G DELIMITED BY SIZE INTO XX
           STOP RUN.
       END PROGRAM PB1527NSTR.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1527NC.
       OBJECT.
       END OBJECT.
       END CLASS PB1527NC.
*>--- test
*> id: pb1527_object_reference_group_image
*> rules: [DOC-A.1-214]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 13.18.60.4 GR22 a) (kb/Work PB1527, DOC-A.1-214): "The amount of storage allocated for an object reference
      *> data item is implementor-defined and is not necessarily the same for every object reference." docs/CONFORMANCE.md
      *> DOC-A.1-214 documents WiseOwl COBOL's amount: 8 bytes, one managed reference. 13.18.60.3 SR14 admits an object
      *> reference as an elementary item subordinate to a type declaration with the STRONG phrase, so a strongly-typed
      *> group COUNTS those 8 positions, and the group's CHARACTER image shows them as the 8-position placeholder
      *> (eight SPACES, never the reference): the group-image determination of DOC-A.1-56, read by DISPLAY and by a
      *> MOVE to a receiver that is not strongly typed (14.9.25.4 GR4: no conversion of data).
      *> 14.9.43.3 SR1 (and 14.9.48.3 SR2) refuse that SAME group as a STRING / UNSTRING operand at compile time - the
      *> negative corpus entry pb1527-string-object-reference-group - so no consumer of the group's characters can
      *> reach a run-time refusal.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE DETERMINATION - NOT FROM A RUN:
      *>   LEN=00011        FUNCTION BYTE-LENGTH(G): PIC X(3) plus one 8-byte reference (15.14.4 rule 1)
      *>   [ABC" "x8]       DISPLAY G: "ABC" then the 8-position placeholder (11 characters)
      *>   [ABC" "x17]      MOVE G TO XX (PIC X(20)): the 11-character image, space-filled to 20
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1527OBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1527C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF STRONG.
          05 A PIC X(3).
          05 R USAGE OBJECT REFERENCE PB1527C.
       01 G TYPE TG.
       01 XX PIC X(20) VALUE ALL "-".
       01 N PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABC" TO A.
           MOVE FUNCTION BYTE-LENGTH(G) TO N.
           DISPLAY "LEN=" N.
           DISPLAY "[" G "]".
           MOVE G TO XX.
           DISPLAY "[" XX "]".
           GOBACK.
       END PROGRAM PB1527OBJ.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1527C.
       OBJECT.
       END OBJECT.
       END CLASS PB1527C.
*>--- test
*> id: l1_usage_packed_decimal_storage
*> rules: [DOC-A.1-215]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 GR11 — USAGE PACKED-DECIMAL: computer storage allocation, alignment
      *> and representation of data (Annex A.1 item 215; docs/CONFORMANCE.md DOC-A.1-215).
      *>
      *> THE RULE. §2023:13.18.60.4 GR11: "The USAGE PACKED-DECIMAL clause specifies that a radix
      *> of 10 is used to represent a numeric item in the storage of the computer.
      *> Furthermore, this clause specifies that each digit position shall occupy the minimum
      *> possible configuration in computer storage. Each implementor specifies the precise
      *> effect of the USAGE PACKED-DECIMAL clause upon the alignment and representation of
      *> the data item in the storage of the computer, including the representation of any
      *> algebraic sign. Sufficient computer storage shall be allocated by the implementor to
      *> contain the maximum range of values implied by the associated decimal picture
      *> character-string. If the WITH NO SIGN phrase is specified the representation of the
      *> data item in the storage of the computer reserves no storage for representing any
      *> sign value."
      *>
      *> W - THE WIDTH, derived from GR11's own two constraints. "Each digit position shall
      *>     occupy the MINIMUM POSSIBLE CONFIGURATION" makes a radix-10 digit a 4-bit nibble
      *>     (ten values need four bits, and a byte holds two of them); "sufficient computer
      *>     storage ... to contain the maximum range" then fixes the byte count:
      *>       d digits + one sign nibble  -> ceil((d+1)/2) = d/2 + 1 bytes (integer divide)
      *>       d digits, WITH NO SIGN      -> ceil(d/2) bytes, since the phrase "reserves no
      *>                                     storage for representing any sign value".
      *>     S9(3)=2, S9(4)=3, S9(5)=3, 9(4)=3, 9(3) NO SIGN=2, 9(4) NO SIGN=2.
      *>     Note the CONTROL in that list: at 3 digits the two forms occupy the SAME 2 bytes
      *>     (123 is X"12 3C" signed and X"01 23" unsigned-no-sign), so only the EVEN digit
      *>     counts discriminate the phrase — a width table that ignored WITH NO SIGN would
      *>     still answer 2 for 9(3) and is caught only by the 9(4) pair, 3 against 2.
      *> DIG - the digit nibbles themselves: BCD, TWO DIGITS PER BYTE, most significant first,
      *>     left-padded with a zero nibble when the digit count is even. 1234 is X"01" X"23"
      *>     ahead of its sign nibble. FUNCTION ORD is 1-based (§2023:15.70.1 "The lowest ordinal
      *>     position is 1") so the bytes read 1+1 = 2 and 35+1 = 36. A digit-per-byte (zoned)
      *>     representation answers 49 50 here; a low-order-first one answers 53 36.
      *> SGN - GR11's "representation of any algebraic sign": a TRAILING sign nibble in the low
      *>     half of the last byte. X"D" negative, X"C" positive, X"F" for an item with no
      *>     operational sign — the last digit byte is therefore X"4D" / X"4C" / X"4F", i.e.
      *>     ORD 78 / 77 / 80. Three legs so the sign is measured, not assumed present.
      *> NOSGN - the WITH NO SIGN branch: every nibble is a digit and there is no sign nibble
      *>     at all, so 1234 is exactly X"12" X"34" -> ORD 19 and 53. If the phrase were
      *>     ignored the two bytes would be X"01" X"23" (ORD 2 and 36) plus a third.
      *> ALIGN - GR11's "alignment" obligation. WiseOwl COBOL's determination is NO alignment: the
      *>     packed leaf starts at the next byte with no implicit FILLER, so X(1) + S9(4)
      *>     PACKED-DECIMAL is 1 + 3 = 4. An implementation aligning it would answer more.
      *> RT - the same bytes decode back to the same value, sign included, and leave the
      *>     neighbouring character leaf intact. The bytes are reached by a group move to an
      *>     alphanumeric item, which §2023:14.9.25.4 GR4 makes a byte transfer ("treated exactly
      *>     as if it were an alphanumeric to alphanumeric elementary move").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1UPKD01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P3   PIC S9(3) USAGE PACKED-DECIMAL.
       01 P4   PIC S9(4) USAGE PACKED-DECIMAL.
       01 P5   PIC S9(5) USAGE PACKED-DECIMAL.
       01 U4   PIC  9(4) USAGE PACKED-DECIMAL.
       01 N3   PIC  9(3) USAGE PACKED-DECIMAL WITH NO SIGN.
       01 N4   PIC  9(4) USAGE PACKED-DECIMAL WITH NO SIGN.
       01 GP.
          05 GP-NEG PIC S9(4) USAGE PACKED-DECIMAL VALUE -1234.
          05 GP-POS PIC S9(4) USAGE PACKED-DECIMAL VALUE 1234.
          05 GP-UNS PIC  9(4) USAGE PACKED-DECIMAL VALUE 1234.
          05 GP-NOS PIC  9(4) USAGE PACKED-DECIMAL WITH NO SIGN
                    VALUE 1234.
       01 XP   PIC X(11).
       01 GA.
          05 GA-A PIC X(1) VALUE "a".
          05 GA-N PIC S9(4) USAGE PACKED-DECIMAL VALUE -1234.
       01 GA2.
          05 GA2-A PIC X(1).
          05 GA2-N PIC S9(4) USAGE PACKED-DECIMAL.
       01 XA   PIC X(4).
       01 OK   PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "W=" FUNCTION BYTE-LENGTH(P3)
               " " FUNCTION BYTE-LENGTH(P4)
               " " FUNCTION BYTE-LENGTH(P5)
               " " FUNCTION BYTE-LENGTH(U4)
               " " FUNCTION BYTE-LENGTH(N3)
               " " FUNCTION BYTE-LENGTH(N4)
           MOVE GP TO XP
           DISPLAY "DIG=" FUNCTION ORD(XP(1:1))
               " " FUNCTION ORD(XP(2:1))
           DISPLAY "SGN=" FUNCTION ORD(XP(3:1))
               " " FUNCTION ORD(XP(6:1))
               " " FUNCTION ORD(XP(9:1))
           DISPLAY "NOSGN=" FUNCTION ORD(XP(10:1))
               " " FUNCTION ORD(XP(11:1))
           DISPLAY "ALIGN=" FUNCTION BYTE-LENGTH(GA)
           MOVE GA TO XA
           MOVE XA TO GA2
           MOVE "NO" TO OK
           IF GA2-N = -1234 AND GA2-A = "a"
               MOVE "YES" TO OK
           END-IF
           DISPLAY "RT=" OK
           GOBACK.
END PROGRAM L1UPKD01.
*>--- test
*> id: l1_encoding_unmarked_non_utf8_is_latin1
*> rules: [DOC-A.1-25, DOC-A.1-26, GR-8.1.3.2-1]
*> accept: [2023]
*> files: [L1LAT1.cpy]
*> portable: unverified
*>---
      *> ISO §2023:8.1.3.2 GR1 (Annex A.1 item 25) - the encoding of the COBOL
      *> character repertoire is the implementor's to define and document.
      *>   cite.py --check 8.1.3.2 "The implementor shall define a
      *>     mapping of each basic letter, basic digit, basic special"
      *>     -> OK 8.1.3.2 1)
      *>   cite.py --check A.1 "25)" -> OK A.1 25)
      *> THE DETERMINATION PINNED (docs/CONFORMANCE.md DOC-A.1-25): a
      *> file with NO byte-order mark is read as UTF-8, or - when it is
      *> not well-formed UTF-8 - as ISO/IEC 8859-1, where every byte is
      *> the character with that code point; the compiler warns
      *> (COBOL5435) and NO byte is replaced by U+FFFD.
      *> THIS FILE is UTF-8 with no mark. Its library text L1LAT1.cpy is
      *> NOT: it holds the bytes 41 E9 5A inside the literal of
      *>   01 VLAT PIC X(3) VALUE "A?Z".
      *> where ? stands for the single byte E9: it begins a three-byte
      *> UTF-8 sequence and 5A is no continuation byte, so the file is
      *> not well-formed UTF-8.
      *> DERIVATION of the one .out line: ISO/IEC 8859-1 maps the byte
      *> E9 to U+00E9 (e acute), so VLAT is "A" U+00E9 "Z" and
      *> FUNCTION ORD of its second position is 234 (the ordinal is the
      *> code point plus one, DOC-A.1-8: 233 + 1). The reading the
      *> previous decoder made, U+FFFD, would give 65534, and a reading
      *> that dropped the byte would leave "AZ" and a blank third
      *> position. DISPLAY separates the two values with "|".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1LAT101.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY L1LAT1.
       01 N PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION ORD(VLAT(2:1)) TO N
           DISPLAY VLAT "|" N
           GOBACK.
END PROGRAM L1LAT101.
*>--- test
*> id: l1_encoding_marked_malformed_is_refused
*> rules: [DOC-A.1-25, DOC-A.1-26, GR-8.1.3.2-2]
*> files: [L1BADMRK.cpy]
*> portable: unverified
*>---
      *> ISO §2023:8.1.3.2 GR1 (Annex A.1 item 25) - the counterpart of
      *> l1_encoding_unmarked_non_utf8_is_latin1.
      *>   cite.py --check 8.1.3.2 "The implementor shall define a
      *>     mapping of each basic letter, basic digit, basic special"
      *>     -> OK 8.1.3.2 1)
      *> THE DETERMINATION PINNED (docs/CONFORMANCE.md DOC-A.1-25): a
      *> file that BEGINS WITH a byte-order mark is read in exactly the
      *> encoding the mark names, and when its content is not well-formed
      *> in that encoding the file is refused (COBOL5434, naming the file
      *> and the byte offset) - the mark states the encoding, so there is
      *> no other reading to fall back to, and no byte is replaced.
      *> THIS FILE is well-formed. Its library text L1BADMRK.cpy begins
      *> with the UTF-8 mark EF BB BF and holds a lone E9 byte inside a
      *> literal, which UTF-8 does not define; the COPY is therefore a
      *> compile-time error at every edition. A reading that kept the
      *> byte (as the unmarked sibling does) or replaced it would
      *> compile this program, so each can fail this test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1BADM01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY L1BADMRK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
