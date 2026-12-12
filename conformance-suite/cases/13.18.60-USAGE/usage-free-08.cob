*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pointer_data
*> rules: [SR-13.18.60.3-9, GR-13.18.60.4-23]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 / §2023:8.4.3.10 / §2023:14.9.39 — COBOL-2002 POINTER data (Phase 1).
      *> A USAGE POINTER item is an 8-byte opaque machine-address handle. NULL is the predefined null
      *> address (the all-zero handle). Phase 1 covers: declaration, SET p TO NULL, SET p TO another
      *> pointer, and equality comparison (= / NOT =) against NULL and against another pointer.
      *> (ADDRESS OF / BASED / ALLOCATE — taking a real address — are deferred to Phase 2; until then every
      *> pointer can only hold NULL, so the comparisons below are all against the null handle.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POINTERDATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
      *> SET a pointer to NULL, then test it is NULL.
           SET P TO NULL.
           IF P = NULL THEN DISPLAY "PNULL=YES" ELSE DISPLAY "PNULL=NO".
           IF P NOT = NULL THEN DISPLAY "PNOTNULL=YES" ELSE DISPLAY "PNOTNULL=NO".
      *> Two null pointers compare equal.
           SET Q TO NULL.
           IF P = Q THEN DISPLAY "PEQQ=YES" ELSE DISPLAY "PEQQ=NO".
      *> Pointer-to-pointer assignment (handle copy), then re-test equality.
           SET P TO Q.
           IF P = Q THEN DISPLAY "AFTERSET=YES" ELSE DISPLAY "AFTERSET=NO".
           GOBACK.
END PROGRAM POINTERDATA.
*>--- test
*> id: l1-display-pointer-operand
*> rules: [SR-13.18.60.3-9, SR-14.9.11.3-1]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.3 SR1 — "Identifier-1 shall not reference a data item of class message-tag, object,
      *> or pointer."
      *> (cite.py --check 14.9.11.3 "Identifier-1 shall not reference a data item of class message-tag,
      *> object, or pointer." -> OK, §2023:14.9.11.3 rule 1.)
      *>
      *> DERIVED BEFORE MEASURING. "Class pointer" in this standard spans THREE categories, not one:
      *> §2023:8.4.3.11.4 GR1 (data-pointer), §2023:8.4.3.12.4 GR1 (function-pointer) and §2023:8.4.3.13.4 GR1
      *> (program-pointer) each say "of class pointer and category …". A USAGE POINTER item is category
      *> data-pointer (§2023:13.18.60 / §2023:8.5.2.6), therefore class pointer, therefore not a legal identifier-1.
      *> So this program shall be REJECTED at every edition where USAGE POINTER exists (2002+; at 85 the
      *> usage-pointer-2002 edition gate rejects the data description entry instead, which is a different
      *> rule's diagnostic — hence reject-at names 2002 2014 2023).
      *>
      *> WHY THIS FIXTURE EXISTS. The rule was UNENFORCED: OperandText.FieldAsString's terminal
      *> `p.Item.Pic switch` enumerated Alphanumeric / NumericEdited / National / Boolean / Numeric / float
      *> and fell through PicCategory.Pointer to `_ => "…ToString()"`, so `DISPLAY WS-PTR` compiled clean
      *> and printed a CLR ManagedPointer carrier — a value with no COBOL meaning. kb/Work PB148 put the
      *> screen on the ONE classifier (IntrinsicArgumentRules.ClassOf) as a reusable operand-CLASS gate, so
      *> all three pointer categories and class object reject through the same COBOL1694, and the
      *> sibling fixtures l1-display-program-pointer-operand and l1-display-object-reference-operand pin
      *> the two categories a USAGE-POINTER-only special case would have left printing CLR text.
      *> The ADMIT side is conformance:cases/14.9.11-DISPLAY/l1_display_admitted_classes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PTR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY WS-PTR
           STOP RUN.
*>--- test
*> id: pb423-move-pointer-receiver
*> rules: [SR-13.18.60.3-9, SR-14.9.25.3-1]
*> portable: unverified
*>---
*> kb/Work PB423, the RECEIVING arm of ISO 1989:2023 14.9.25.3 SR1: "The class of identifier-1 or
*> identifier-2 shall not be index, message-tag, object, or pointer." The rule names BOTH operand positions,
*> and this case is the one the compiler's two-arm dispatch left unfixed - the sending arm had already been
*> routed through the 8.5.2.1 Table-2 class reader while the receiving arm still asked one hand-written USAGE
*> (Usage.Index).
*>
*> Measured before the fix: `MOVE NULL TO P` reached the BACKEND and surfaced a Roslyn message about the
*> GENERATED C# - "error CS0029: Cannot implicitly convert type 'string' to
*> 'WiseOwl.Cobol.Runtime.ManagedPointer'" - in place of a COBOL diagnostic. 13.18.60.3 SR9 is the rule the
*> programmer wants instead: a data-pointer data item may be referenced "in a SET statement", never a MOVE.
*>
*> The sender is an alphanumeric data item, a legal MOVE sender, so the receiver is the ONLY violation: `MOVE NULL
*> TO P` (this case's original spelling) now stops at the sender, which ISO 8.4.3.10.3 SR1 refuses first
*> (COBOL2576, kb/Work PB1427), and would no longer witness the receiving arm.
*>
*> The edition band starts at 2002 because USAGE POINTER is a COBOL-2002 element (13.18.60); below it the
*> declaration itself is gated and the program would be rejected for a different reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB423PTRRECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           MOVE A TO P
           STOP RUN.
*>--- test
*> id: pb423-move-pointer-sender
*> rules: [SR-13.18.60.3-9, SR-14.9.25.3-1]
*> portable: unverified
*>---
*> kb/Work PB423, the SENDING arm of ISO 1989:2023 14.9.25.3 SR1: "The class of identifier-1 or identifier-2
*> shall not be index, message-tag, object, or pointer." 8.5.2.1 Table 2 puts the data-pointer,
*> function-pointer and program-pointer categories in class POINTER, so a USAGE POINTER item is barred from
*> EITHER operand position, whatever the other operand is; 13.18.60.3 SR9 lists the references a data-pointer
*> data item may appear in and a MOVE is not among them.
*>
*> Measured before the fix: this program compiled, ran and printed Y=[WiseOwl.Cobol] - the CLR type name of the
*> pointer carrier, deposited into a user's alphanumeric item with no diagnostic anywhere. The screen asked
*> only class INDEX, excused by a comment asserting the other three classes "cannot reach a bound MOVE yet".
*>
*> The edition band starts at 2002 because USAGE POINTER is a COBOL-2002 element (13.18.60); below it the
*> declaration itself is gated and the program would be rejected for a different reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB423PTRSEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "HELLO".
       01 P USAGE POINTER.
       01 Y PIC X(8).
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X
           MOVE P TO Y
           STOP RUN.
