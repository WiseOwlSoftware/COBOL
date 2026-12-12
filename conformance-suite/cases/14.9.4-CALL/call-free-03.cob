*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb133_arg_mismatch_lenient
*> rules: [GR-14.9.4.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB133 wave C2b - the GR3d gate's LENIENT half: with checking NOT enabled (14.6.13.1.1),
      *> the same one-argument call to a two-formal program PROCEEDS - the missing trailing argument
      *> behaves as OMITTED (the documented posture; the design doc's "a missing parameter behaves as
      *> omitted"), so the callee runs and its reference to L-B reads the benign lenient zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "AM1S" USING W-A
           GOBACK.
       END PROGRAM AM1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AM1S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B.
       P.
           DISPLAY "S-RAN B=" L-B
           GOBACK.
       END PROGRAM AM1S.
*>--- test
*> id: pb5762-call-by-reference-subscript-bound-2023
*> rules: [GR-14.9.4.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB5762 - EC-BOUND-SUBSCRIPT AT A TABLE ELEMENT PASSED BY REFERENCE.
      *> §2023:14.9.4.4 GR3: "If an exception condition exists, no program is called and execution proceeds as specified in
      *> general rule 3g" (cite.py --check validated), and §2023:8.4.2.3.4 GR2 (--check validated) makes a subscript greater than the
      *> highest permissible occurrence number the EC-BOUND-SUBSCRIPT condition. A table whose element is an argument
      *> BY REFERENCE with a variable subscript is held in cell storage, and a reference to any element of it locates the
      *> element by a window, not by the table accessor; the subscript's range test is owed there as at every other
      *> reference. >>TURN is COBOL-2002 (§2023:7.3.25); the refusal at 85 is pinned by pb5762-call-by-reference-subscript-below-2002.
      *>
      *> WHY EACH LEG CAN FAIL (before PB5762 the window carried no range test, so legs 1 and 2 raised nothing):
      *>   1  IX = 4 (> 3): MOVE T(IX) TO A4        -> DECL-BOUND, then "M1 END"
      *>   2  IX = 4: CALL ... USING T(IX)         -> DECL-BOUND, the callee is NOT called, then "M2 END"
      *>   3  IX = 2 (in range): the same CALL     -> the callee runs on T(2) = "BBBB", then "M3 END"
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5762B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 T PIC X(4) OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 4.
       01 A4 PIC X(4) VALUE "ARG4".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BOUND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-BOUND-P.
           DISPLAY "DECL-BOUND [" FUNCTION EXCEPTION-STATUS "]"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE "BBBB" TO T(2)
           MOVE T(IX) TO A4
           DISPLAY "M1 END"
           CALL "PB5762BS" USING T(IX)
           DISPLAY "M2 END"
           MOVE 2 TO IX
           CALL "PB5762BS" USING T(IX)
           DISPLAY "M3 END"
           GOBACK.
       END PROGRAM PB5762B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5762BS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L4 PIC X(4).
       PROCEDURE DIVISION USING L4.
           DISPLAY "S RAN [" L4 "]"
           GOBACK.
       END PROGRAM PB5762BS.
*>--- test
*> id: pb606-call-not-on-propagated-below-2002
*> rules: [GR-14.9.4.4-3]
*> portable: unverified
*>---
      *> The REJECT half of conformance:cases/14.9.4-CALL/pb606_call_not_on_propagated
      *> (kb/Work PB606). ISO 14.9.4.4 GR3 i)'s "if an exception condition
      *> is propagated from the called program" needs the GOBACK RAISING
      *> phrase (14.9.18) and USE AFTER EXCEPTION CONDITION - ISO/IEC
      *> 1989:2002 introductions. At COBOL-85 this source does not describe
      *> a program, so the compiler refuses the first construct the edition
      *> does not have with COBOL0900 rather than running NOT ON
      *> EXCEPTION over a dropped condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606N85.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB606N85S"
               NOT ON EXCEPTION DISPLAY "NOT-ON"
           END-CALL.
           STOP RUN.
       END PROGRAM PB606N85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606N85S.
       PROCEDURE DIVISION RAISING EC-USER-PB6N.
       S-P.
           GOBACK RAISING EXCEPTION EC-USER-PB6N.
       END PROGRAM PB606N85S.
*>--- test
*> id: pb606_call_not_on_propagated
*> rules: [GR-14.9.4.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB606 - ISO 14.9.4.4 GR3 i): "If an exception condition
      *> is propagated from the called program, execution continues as
      *> specified in 14.6.13.1, Exception conditions; otherwise, control
      *> is transferred to the end of the CALL statement or, if the NOT ON
      *> EXCEPTION phrase is specified, to imperative-statement-2". The
      *> two outcomes are ALTERNATIVES: a propagated condition never also
      *> runs NOT ON EXCEPTION, and 14.6.13.1.4 3) says the same for a
      *> nonfatal condition whose declarative completes normally.
      *> 14.9.18.4 GR1 b) raises the propagated condition in the activator
      *> only if checking for it is enabled THERE, so EC-USER-PB6B (never
      *> turned on) propagates nothing and NOT ON EXCEPTION runs.
      *>
      *> C1 EC-USER-PB6A, declarative RESUMEs AT NEXT STATEMENT -> DECL-A
      *> C2 EC-USER-PB6C, declarative completes normally      -> DECL-C
      *> C3 EC-USER-PB6B, checking not enabled -> NOT ON runs  -> NOT-ON-3
      *> C4 a plain GOBACK, nothing propagated -> NOT ON runs  -> NOT-ON-4
      *> C5 ON and NOT ON both written, C1's callee -> neither phrase runs
      >>TURN EC-USER-PB6A CHECKING ON
      >>TURN EC-USER-PB6C CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606M.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DA SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-PB6A.
       DA-P.
           DISPLAY "DECL-A".
           RESUME AT NEXT STATEMENT.
       DC SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-PB6C.
       DC-P.
           DISPLAY "DECL-C".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL "PB606A"
               NOT ON EXCEPTION DISPLAY "NOT-ON-1"
           END-CALL.
           DISPLAY "AFTER-1".
           CALL "PB606C"
               NOT ON EXCEPTION DISPLAY "NOT-ON-2"
           END-CALL.
           DISPLAY "AFTER-2".
           CALL "PB606B"
               NOT ON EXCEPTION DISPLAY "NOT-ON-3"
           END-CALL.
           DISPLAY "AFTER-3".
           CALL "PB606N"
               NOT ON EXCEPTION DISPLAY "NOT-ON-4"
           END-CALL.
           DISPLAY "AFTER-4".
           CALL "PB606A"
               ON EXCEPTION DISPLAY "ON-5"
               NOT ON EXCEPTION DISPLAY "NOT-ON-5"
           END-CALL.
           DISPLAY "AFTER-5".
           GOBACK.
       END PROGRAM PB606M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606A.
       PROCEDURE DIVISION RAISING EC-USER-PB6A.
       A-P.
           GOBACK RAISING EXCEPTION EC-USER-PB6A.
       END PROGRAM PB606A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606B.
       PROCEDURE DIVISION RAISING EC-USER-PB6B.
       B-P.
           GOBACK RAISING EXCEPTION EC-USER-PB6B.
       END PROGRAM PB606B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606C.
       PROCEDURE DIVISION RAISING EC-USER-PB6C.
       C-P.
           GOBACK RAISING EXCEPTION EC-USER-PB6C.
       END PROGRAM PB606C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606N.
       PROCEDURE DIVISION.
       N-P.
           GOBACK.
       END PROGRAM PB606N.
*>--- test
*> id: pb165_dynamic_length_boundary
*> rules: [GR-14.9.4.4-3, GR-14.9.4.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB165 - a DYNAMIC LENGTH formal parameter across the activation boundary, the THIRD length
      *> regime (13.18.19: "the length of the data item defined by the entry can vary. The minimum length of
      *> the data item is zero"; 13.18.19.3 SR1 pins its PICTURE at exactly ONE 'X' or 'N' symbol).
      *>   REF  14.2.3 GR8 - "the activated runtime element operates as if the formal parameter occupies the
      *>        same storage area as the argument": the callee sees the argument's CURRENT 7 characters, and
      *>        its own MOVE of a 2-character value leaves the caller's item at length 2 (no padding -
      *>        8.5.1.10.4 / 13.18.19.4 GR1).
      *>   CON  14.2.3 GR9's SECOND regime - for a NESTED call the allocated record is "a dynamic-length
      *>        elementary item of the same category and described with the same dynamic-length-structure-name
      *>        as the formal parameter", with the argument as the sending operand of a MOVE: the 7-character
      *>        argument arrives whole, and the callee's store does NOT reach the caller.
      *> Measured before PB165: BOTH printed length 1 and a single character, because the formal-carrier width
      *> dispatch had an ANY LENGTH arm and a fixed arm and no DYNAMIC LENGTH arm - so it took the fixed arm at
      *> the item's PICTURE length, which SR1 guarantees is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCDEFG" TO D
           CALL "PB165DR" AS NESTED USING D
           DISPLAY "REF-AFTER=[" D "] LEN=" FUNCTION LENGTH(D)
           MOVE "ABCDEFG" TO D
           CALL "PB165DC" AS NESTED USING BY CONTENT D
           DISPLAY "CON-AFTER=[" D "] LEN=" FUNCTION LENGTH(D)
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165DR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING LD.
       M1.
           DISPLAY "REF-IN=[" LD "] LEN=" FUNCTION LENGTH(LD)
           MOVE "ZY" TO LD
           GOBACK.
       END PROGRAM PB165DR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165DC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LE PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING LE.
       M2.
           DISPLAY "CON-IN=[" LE "] LEN=" FUNCTION LENGTH(LE)
           MOVE "QP" TO LE
           GOBACK.
       END PROGRAM PB165DC.
       END PROGRAM PB165D.
*>--- test
*> id: pb165_returning_wide_carrier
*> rules: [GR-14.9.4.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB165 closing GR-14.9.4.4-4 - ISO 14.9.4.4 GR4: "If a RETURNING phrase is specified, the
      *> result of the activated program is placed into identifier-3." The delivery has to be TOTAL over the
      *> carriers this compiler emits. Measured before PB165: the character-shaped delivery leg stored only
      *> into a string carrier or, via long.TryParse, a long one - so a result reaching a PIC 9(30)
      *> identifier-3 (an Int128/UInt128 carrier, i.e. EVERY receiver past 18 digits) was DISCARDED with no
      *> store and no diagnostic; R kept its previous value 7. Here the pair is a DYNAMIC (Format 1) CALL,
      *> where no bind-time 14.8.3 screen exists, and the callee's returning item is category alphanumeric
      *> while identifier-3 is category numeric - a pair 14.8.3.3 declares non-conforming, which 14.9.4.4 GR3d
      *> makes EC-PROGRAM-ARG-MISMATCH when checking is enabled in both elements. It is NOT enabled here, so
      *> the call proceeds; what GR4 forbids is the result not arriving at all. The digit image "000123" is
      *> what the receiver would have seen had the pair conformed by length, and that is what it receives.
      *> W pins the same GR4 sentence on the CONFORMING wide pair, so the golden fails if the total delivery
      *> were "fixed" by breaking the identical-description case. P pins GR4 over a USAGE POINTER returning
      *> item - the carrier whose missing StoreReturn leg was a raw Roslyn CS1503 on conforming source before
      *> kb/Work PB133 wave B, and which the totality rule now keeps loud rather than lost if it regresses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(30) VALUE 7.
       01 W PIC 9(30) VALUE 0.
       01 P USAGE POINTER.
       01 T PIC X(4) VALUE "TGT".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB165RC" RETURNING R
           DISPLAY "R=" R
           CALL "PB165RW" RETURNING W
           DISPLAY "W=" W
           SET P TO ADDRESS OF T
           CALL "PB165RP" RETURNING P
           IF P = NULL
             DISPLAY "P=NULL"
           ELSE
             DISPLAY "P=NOT-NULL"
           END-IF
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165RC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(6).
       PROCEDURE DIVISION RETURNING LR.
       M1.
           MOVE "000123" TO LR
           GOBACK.
       END PROGRAM PB165RC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165RW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LW PIC 9(30).
       PROCEDURE DIVISION RETURNING LW.
       M2.
           MOVE 123456789012345678901234567890 TO LW
           GOBACK.
       END PROGRAM PB165RW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165RP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION RETURNING LP.
       M3.
           SET LP TO NULL
           GOBACK.
       END PROGRAM PB165RP.
       END PROGRAM PB165R.
*>--- test
*> id: pb962_returning_content_transfer
*> rules: [GR-14.9.4.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB962 - A RETURNING ITEM DELIVERS ITS CONTENT, NOT A RE-PARSED VALUE.
      *>
      *> 14.6.5: "The result of the execution of a program, function, or method that specifies a RETURNING
      *> phrase in its procedure division header, is the content of the data item referenced by that
      *> RETURNING phrase", and "the result is placed in the data item referenced by that RETURNING phrase of
      *> that activating statement". 14.8.3.3: a conforming receiver has "the same ALIGN, BLANK WHEN ZERO,
      *> DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses" - every pair below is identically
      *> described, so each delivery is a content transfer under ONE description.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   D1 - P962S's returning item holds three SPACES (written through its REDEFINES). They are its
      *>        content, and the redefined receiver RSP takes them as they stand. This used to ABORT the run
      *>        unit with EC-PROGRAM-ARG-MISMATCH: the character result was re-parsed as a number.
      *>   D2 - P962N returns -12.5 in PIC S9(3)V9 (native storage in the callee). The receiver RIM is held as
      *>        its character image (it is redefined), and its image is 012N: digits 0125 with the negative
      *>        sign over-punched into the last digit (5 -> N, DOC-A.1-177's default convention). It used to
      *>        arrive as 012E (+12.5): the delivery wrote the value's C# text "-125", which dropped the sign.
      *>   D3 - the same result into a natively held receiver of the same description: 012N (the control).
      *>   D4 - P962P returns 12345 in PIC 9(5) COMP-3 whose storage is its character image (redefined); the
      *>        receiver RP has the same description and receives the same value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RSP PIC 9(3) VALUE 999.
       01 RSPX REDEFINES RSP PIC X(3).
       01 RIM PIC S9(3)V9 VALUE 999.
       01 RIMX REDEFINES RIM PIC X(4).
       01 RN PIC S9(3)V9 VALUE 999.
       01 RP PIC 9(5) COMP-3 VALUE 1.
       PROCEDURE DIVISION.
           CALL "P962S" RETURNING RSP
           DISPLAY "D1 [" RSPX "]"
           CALL "P962N" RETURNING RIM
           DISPLAY "D2 [" RIMX "]"
           CALL "P962N" RETURNING RN
           DISPLAY "D3 [" RN "]"
           CALL "P962P" RETURNING RP
           DISPLAY "D4 [" RP "]"
           GOBACK.
       END PROGRAM P962M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       01 RX REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE SPACES TO RX
           GOBACK.
       END PROGRAM P962S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(3)V9.
       PROCEDURE DIVISION RETURNING R.
           MOVE -12.5 TO R
           GOBACK.
       END PROGRAM P962N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(5) COMP-3.
       01 RX REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 12345 TO R
           GOBACK.
       END PROGRAM P962P.
*>--- test
*> id: pb130-call-by-value-format1
*> rules: [GR-14.9.4.4-5, FMT-14.9.4.2]
*> portable: unverified
*>---
      *> ISO 14.9.4.2 Format 1's USING brace prints BY REFERENCE and BY CONTENT only (the repaired figure
      *> notes' required-word list has no VALUE; SR21-SR23 sit under Format 2). The old binder accepted
      *> BY VALUE without the AS phrase and passed a GR5-impossible mode (kb/Work PB130).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB130NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           CALL "X" USING BY VALUE N
           STOP RUN.
*>--- test
*> id: pb3227_format2_keywordless_shares_storage
*> rules: [GR-14.9.4.4-5, GR-14.9.4.4-8, GR-14.9.4.4-9, GR-14.2.3-8]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3227. ISO 14.9.4.4 GR5 ("Both the BY CONTENT and BY REFERENCE phrases are transitive across the
      *> parameters that follow them") is printed under FORMAT 1. In Format 2, GR9 decides an argument written without
      *> BY REFERENCE, BY CONTENT or BY VALUE from its CORRESPONDING FORMAL: a) 1. BY REFERENCE when the formal is BY
      *> REFERENCE and the argument meets SR3, whatever phrase an earlier argument wrote. 14.2.3 GR8: "If the argument is
      *> passed by reference, the activated runtime element operates as if the formal parameter occupies the same storage
      *> area as the argument." So when NUM is passed twice BY REFERENCE, to A (redefined by AX) and to B, a store through
      *> AX is B's value at once: each callee displays B: 5678, and the caller's NUM is 5678 after each CALL.
      *> Why each leg can fail: the storage claim that keeps a by-reference argument in one shared area used to apply
      *> GR5 to Format 2 too, so a keyword-less NUM after BY VALUE (leg 1) or BY CONTENT (legs 2 and 4) was not claimed,
      *> and A held a private copy: B displayed the old 1234. Leg 3: the later argument's B-AND steers the keyword-less
      *> NUM into the boolean node of the parse, and GR8 ("An argument that consists merely of a single identifier or
      *> literal is regarded as an identifier") still makes it identifier-2; the claim read only the arithmetic node and
      *> missed it. Leg 4 is Format 2 by the bare program-prototype-name (14.9.4.2, the AS phrase omitted), declared in
      *> the REPOSITORY paragraph; the program prototype definition in the group gives its formals (12.3.8.4 GR10 b)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227PRO IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 C PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING C A B.
       END PROGRAM PB3227PRO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3227PRO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) BINARY VALUE 7.
       01 NUM PIC 9(4) VALUE 1234.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           CALL "PB3227VAL" AS NESTED USING BY VALUE N NUM NUM
           DISPLAY "AFTER 1: " NUM
           MOVE 1234 TO NUM
           CALL "PB3227REF" AS NESTED USING BY CONTENT N NUM NUM
           DISPLAY "AFTER 2: " NUM
           MOVE 1234 TO NUM
           CALL "PB3227BOO" AS NESTED USING NUM NUM BY CONTENT B1 B-AND B2
           DISPLAY "AFTER 3: " NUM
           MOVE 1234 TO NUM
           CALL PB3227PRO USING BY CONTENT N NUM NUM
           DISPLAY "AFTER 4: " NUM
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE V BY REFERENCE A B.
           MOVE "5678" TO AX
           DISPLAY "B 1: " B
           GOBACK.
       END PROGRAM PB3227VAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227REF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 C PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING C A B.
           MOVE "5678" TO AX
           DISPLAY "B 2: " B
           GOBACK.
       END PROGRAM PB3227REF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227BOO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       01 C PIC 1.
       PROCEDURE DIVISION USING A B C.
           MOVE "5678" TO AX
           DISPLAY "B 3: " B
           GOBACK.
       END PROGRAM PB3227BOO.
       END PROGRAM PB3227MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227PRO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 C PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING C A B.
           MOVE "5678" TO AX
           DISPLAY "B 4: " B
           GOBACK.
       END PROGRAM PB3227PRO.
*>--- test
*> id: pb237-call-prototype-argument-count
*> rules: [GR-14.9.4.4-7]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.4.4 general rule 7: "If the NESTED phrase is not specified,
      *> program-prototype-name-1 is used to determine the characteristics of the
      *> called program." 12.3.8.4 GR10 a) takes those characteristics from the
      *> same-externalized-name program definition in this compilation group, and
      *> 14.9.4.3 SR25 makes 14.8.2's conformance rules apply. 14.8.2.1: "The number of
      *> arguments in the activating element shall be equal to the number of formal
      *> parameters in the activated element" (trailing OPTIONAL formals excepted) -
      *> two arguments are supplied where the callee declares one.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237NCE IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9(4).
       PROCEDURE DIVISION USING LK-A.
       END PROGRAM PB237NCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237NARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM ARG-PROTO AS "PB237NCE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 1.
       01 WS-B PIC 9(4) VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           CALL ARG-PROTO USING WS-A WS-B.
           STOP RUN.
       END PROGRAM PB237NARG.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237NCE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9(4).
       PROCEDURE DIVISION USING LK-A.
       CMAIN.
           GOBACK.
       END PROGRAM PB237NCE.
*>--- test
*> id: pb3760_grouped_literal_before_boolean_argument_refused
*> rules: [GR-14.9.4.4-8]
*> portable: unverified
*>---
*> kb/Work PB3760 review R1-1, the sibling of pb3760_parenthesized_literal_group_formal_refused with a LATER boolean
*> argument. (3) is an arithmetic expression, not "merely ... a single identifier or literal":
*>   cite.py --check 14.9.4.4 "An argument that consists merely of a single identifier or literal is regarded as an identifier or literal rather than an arithmetic or boolean expression"
*>   -> OK  14.9.4.4 8)  (General rules)
*> and opposite the group formal LX 14.8.2.2 rule 2's MOVE question refuses it (COBOL1688), whatever follows it.
*> The B-AND of the second argument sends the parser's boolean look-ahead over the whole statement, so (3) is parsed
*> in a boolean-expression node, whose grouping parentheses the argument reduction used to unwrap to the literal 3:
*> the group formal then stored "3     ".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760H.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B1V PIC 1(4) USAGE BIT VALUE B"1010".
01 B2V PIC 1(4) USAGE BIT VALUE B"0110".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3760HX" AS NESTED USING BY CONTENT (3) BY CONTENT B1V B-AND B2V
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760HX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(6).
01 LB PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING LX LB.
    GOBACK.
END PROGRAM PB3760HX.
END PROGRAM PB3760H.
*>--- test
*> id: pb3760_grouped_nonnumeric_literal_argument_refused
*> rules: [GR-14.9.4.4-8]
*> portable: unverified
*>---
*> kb/Work PB3760 review R1-1. ("AB") is neither literal-2 (it does not consist "merely of a single identifier or
*> literal", 14.9.4.4 8)) nor arithmetic-expression-1 (8.8.1.1 builds one from numeric operands), and as a
*> boolean-expression-1 it is the form
*>   cite.py --check 8.8.2 "a boolean expression enclosed in parentheses" -> OK  8.8.2
*> whose operand "AB" is no boolean operand, so the CALL is refused (COBOL1511). Without the later B-AND the argument
*> is not a boolean node at all and is a syntax error; with it, the argument reduction used to unwrap the
*> parentheses to the literal "AB" and pass it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B1V PIC 1(4) USAGE BIT VALUE B"1010".
01 B2V PIC 1(4) USAGE BIT VALUE B"0110".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3760KX" AS NESTED USING ("AB") B1V B-AND B2V
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760KX.
DATA DIVISION.
LINKAGE SECTION.
01 LX PIC X(2).
01 LB PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING LX LB.
    GOBACK.
END PROGRAM PB3760KX.
END PROGRAM PB3760K.
