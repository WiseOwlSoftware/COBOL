*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb416-initialize-target-renames
*> rules: [SR-14.9.20.3-5]
*> portable: unverified
*>---
*> kb/Work PB416 — ISO 14.9.20.3 SR5: "The data description entry for the data item referenced by identifier-1
*> shall not contain a RENAMES clause." A level-66 entry (13.18.45) is COBOL-85, and so is this rule.
*> The check, its citation and its diagnostic code all EXISTED before PB416 and none of them could fire: the
*> only call site sat inside the arm taken when the reference does NOT resolve, and a 66 entry resolves
*> perfectly well. It fell through to the unsupported-place-kind arm and shipped as an unhandled run-time
*> NotImplementedCobolFeatureException naming a missing COMPILER feature — pointing the reader at this
*> compiler instead of at their own illegal program. The check now asks the RESOLVED item.
*> The positive control is conformance-suite/cases/14.9.20-INITIALIZE/pb416_initialize_operand_screens_85 T5: a 66 entry BESIDE
*> identifier-1 is not a RENAMES clause in identifier-1's own entry, and INITIALIZE of that group is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416NRN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 N PIC 9(4) VALUE 1.
          05 A PIC X(4) VALUE "abcd".
       66 R66 RENAMES N THRU A.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE R66.
           STOP RUN.
*>--- test
*> id: pb966-initialize-level66-alias
*> rules: [SR-14.9.20.3-5]
*> portable: unverified
*>---
      *> kb/Work PB966 - INITIALIZE REFUSES A LEVEL-66 IDENTIFIER-1 OF EITHER RENAMES FORM.
      *> 14.9.20.3 SR5: "The data description entry for the data item referenced by identifier-1 shall
      *> not contain a RENAMES clause." GALIAS renames the group SG WITHOUT the THROUGH phrase; by
      *> 13.18.45.4 GR1 it shares SG's attributes and storage, but its own data description entry is the
      *> one containing the RENAMES clause. The screen asked SG's entry, and this program compiled and
      *> initialized SG; the THROUGH form was already refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB966NIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 SG.
             10 S1 PIC X(3) VALUE "ABC".
          05 S2 PIC X(3) VALUE "DEF".
       66 GALIAS RENAMES SG.
       PROCEDURE DIVISION.
           INITIALIZE GALIAS
           DISPLAY SRC
           STOP RUN.
*>--- test
*> id: pb415_initialize_national_group_sender
*> rules: [SR-14.9.20.3-8, GR-14.9.20.4-1, FMT-14.9.20.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB415 — ISO §2023:14.9.20.4 GR1, SECOND SENTENCE: "When identifier-2 references a bit group item or
      *> a national group item, identifier-2 is processed as an elementary data item."
      *>
      *> ⛔ THIS SENTENCE WAS UNREACHABLE, NOT UNIMPLEMENTED. §2023:14.9.20.3 SR4 admits identifier-2 only where a
      *> MOVE (or SET) from it to an item of the named category would be valid, so a NATIONAL GROUP sender needs
      *> the category-name NATIONAL — and NATIONAL was one of the eight of §2023:14.9.20.2's thirteen category names
      *> the grammar could not spell. With the words landed the rule can be measured for the first time.
      *>
      *> EXPECTED, DERIVED BEFORE THE RUN:
      *>   NG is `GROUP-USAGE NATIONAL` with two national children holding N"ab" and N"cde" — five national
      *>   character positions in total. GR1 sentence 2 makes it ONE elementary national sending item, so the
      *>   implicit MOVE of §2023:14.9.20.4 GR4 moves all five positions into N1 (PIC N(5)) → "abcde". A1 is category
      *>   alphanumeric, names no category in the phrase, and GR5c therefore leaves it at "xyz".
      *>   (GR1 sentence 1 — identifier-1 as a bit/national GROUP is processed as a GROUP — is pinned elsewhere;
      *>   this file is the sentence-2 witness.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415NGSND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 SA PIC N(2).
          05 SB PIC N(3).
       01 G.
          05 N1 PIC N(5) VALUE N"zzzzz".
          05 A1 PIC X(3) VALUE "xyz".
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"ab" TO SA.
           MOVE N"cde" TO SB.
           INITIALIZE G REPLACING NATIONAL DATA BY NG.
           DISPLAY "N1=[" N1 "] A1=[" A1 "]".
           GOBACK.
END PROGRAM PB415NGSND.
*>--- test
*> id: pb418_initialize_dynamic_length_senders
*> rules: [SR-14.9.20.3-8, GR-14.9.20.4-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB418 / PB415 — ⚖ DETERMINATION D-DL1 (docs/CONFORMANCE.md §3): ISO 14.9.20.4 GR7, "When a
      *> dynamic-length elementary item is initialized, its length is set to zero", is the GR6c arm's rule, not
      *> a post-pass over all three sending-operand arms. The sibling golden initialize_dynamic_length pins the
      *> GR6c pole (a bare INITIALIZE); this one pins the two poles GR7 must NOT reach, and the ordering between
      *> them. Every expected value below is derived from the rules, not measured:
      *>   L1 GR6a3 — "The actual sending-operand is a literal that, when moved to the receiving-operand with a
      *>      MOVE statement, produces the same result as the initial value of the data item as produced by the
      *>      application of the VALUE clause" — and 8.6.4, "When the data description entry of a dynamic-length
      *>      elementary item contains a VALUE clause, the rules of the VALUE clause define the length of that
      *>      item in its initial state". DV's initial state is 5 characters "hello", so TO VALUE restores 05.
      *>   L2 14.9.20.3 SR8 — "If the REPLACING phrase is specified, literal-1 or the data item referenced by
      *>      identifier-2 is the sending operand." The sender is the 3-character "ABC", so DN takes 03.
      *>   L3 GR6c gives an alphanumeric receiver "Figurative constant alphanumeric SPACES", whose length is one
      *>      character by 8.3.3.6.4 GR3b; GR7 is what makes it 00 instead — 13.18.19.4 GR1's minimum.
      *>   L4 8.3.3.6.4 GR3b again, from the VALUE side: a figurative VALUE other than ALL literal-1 is ONE
      *>      character, so DF's initial state is one space and GR6a3 restores 01 — NOT 00. This is the line
      *>      that separates D-DL1 from the unconditional reading most sharply.
      *>   L5 GR8 - elementary items of a group are initialized in definition order; DG takes its own VALUE
      *>      (GR6a3) and the fixed-length sibling FX takes its VALUE padded by the MOVE rules.
      *>   L6 GR5c is a disjunction tested in order: DV qualifies through GR5c1 (VALUE), so GR6a governs and the
      *>      DEFAULT phrase cannot overwrite it - 05 again.
      *>   L7 DN carries no VALUE clause, so GR5c1b and GR5c1c are both false; it qualifies through GR5c3
      *>      (DEFAULT) and GR6c + GR7 give 00.
      *> DYNAMIC LENGTH is COBOL-2014 (8.5.1.10 / 13.18.19); the negative below it is
      *> conformance-suite/cases/14.9.20-INITIALIZE/pb418-initialize-dynamic-length-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB418DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DV PIC X DYNAMIC LENGTH LIMIT IS 30 VALUE "hello".
       01 DN PIC X DYNAMIC LENGTH LIMIT IS 30.
       01 DF PIC X DYNAMIC LENGTH LIMIT IS 30 VALUE SPACE.
       01 G.
          05 DG PIC X DYNAMIC LENGTH LIMIT IS 30 VALUE "world".
          05 FX PIC X(4) VALUE "QQ".
       01 WN PIC 9(2).
       PROCEDURE DIVISION.
           MOVE "ZZZZZZZ" TO DV
           INITIALIZE DV ALL TO VALUE
           MOVE FUNCTION LENGTH(DV) TO WN
           DISPLAY "L1 VALUE LEN=" WN " [" DV "]"
           MOVE "ZZZZZZZ" TO DN
           INITIALIZE DN REPLACING ALPHANUMERIC DATA BY "ABC"
           MOVE FUNCTION LENGTH(DN) TO WN
           DISPLAY "L2 REPL  LEN=" WN " [" DN "]"
           INITIALIZE DV
           MOVE FUNCTION LENGTH(DV) TO WN
           DISPLAY "L3 DFLT  LEN=" WN " [" DV "]"
           MOVE "ZZZZZZZ" TO DF
           INITIALIZE DF ALL TO VALUE
           MOVE FUNCTION LENGTH(DF) TO WN
           DISPLAY "L4 FIGVL LEN=" WN " [" DF "]"
           MOVE "ZZZZZZZ" TO DG
           MOVE "ZZZZ" TO FX
           INITIALIZE G ALL TO VALUE
           MOVE FUNCTION LENGTH(DG) TO WN
           DISPLAY "L5 GROUP LEN=" WN " [" DG "] FX=[" FX "]"
           MOVE "ZZZZZZZ" TO DV
           INITIALIZE DV ALL TO VALUE THEN TO DEFAULT
           MOVE FUNCTION LENGTH(DV) TO WN
           DISPLAY "L6 VDEF  LEN=" WN " [" DV "]"
           MOVE "ZZZZZZZ" TO DN
           INITIALIZE DN ALL TO VALUE THEN TO DEFAULT
           MOVE FUNCTION LENGTH(DN) TO WN
           DISPLAY "L7 VDEFN LEN=" WN " [" DN "]"
           GOBACK.
END PROGRAM PB418DYN.
*>--- test
*> id: pb3966-initialize-replacing-data-pointer-names-receiver
*> rules: [SR-14.9.39.3-19, GR-14.9.20.4-4, GR-13.18.60.4-23]
*> portable: unverified
*>---
*> kb/Work PB3966 - the refusal of pb3817-initialize-replacing-restricted-data-pointer, now for a restricted
*> pointer that is SUBORDINATE to the INITIALIZE operand. 14.9.20.4 GR4 makes the REPLACING store, per receiving
*> operand, "SET receiving-operand TO sending-operand"; 14.9.39.3 SR19 holds that SET ("If identifier-5
*> references a restricted data-pointer, identifier-6 shall be the predefined address NULL or shall reference a
*> data-pointer restricted to the same type") and 13.18.60.4 GR23 says a restricted data-pointer "shall contain
*> only the predefined address NULL or the address of a data item of the specified type". GRP is a strongly-typed
*> group (13.18.60.3 SR14 admits a pointer clause only in one) and the receiver is PR, which the INITIALIZE
*> never names: PR is restricted to TT, PU is not. The program-pointer, function-pointer and object-reference
*> arms of the same screen already name the statement and the receiver; the data-pointer arm named neither, so
*> the user was told about 'PU' alone and could not find PR in a group of many pointers.
*> cite.py: OK  14.9.39.3 19)  /  OK  13.18.60.4 23)  /  OK  14.9.20.4 4)
*> Refused COBOL0869 at every edition that has TYPEDEF; below 2002 the whole family draws the introduction gate.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3966N1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TT TYPEDEF STRONG.
   05 TT-A PIC X(4).
01 PTR-T TYPEDEF USAGE POINTER TO TT.
01 GT TYPEDEF STRONG.
   05 PR TYPE PTR-T.
   05 PQ USAGE POINTER.
01 GRP TYPE GT.
01 PU USAGE POINTER.
PROCEDURE DIVISION.
MAIN-P.
    INITIALIZE GRP REPLACING DATA-POINTER DATA BY PU
    STOP RUN.
*>--- test
*> id: pb3966-initialize-replacing-data-pointer-restricted-sender-names-receiver
*> rules: [SR-14.9.39.3-19, GR-14.9.20.4-4, GR-13.18.60.4-23]
*> portable: unverified
*>---
*> kb/Work PB3966 - the converse direction of pb3966-initialize-replacing-data-pointer-names-receiver:
*> 14.9.39.3 SR19's continuation is "If identifier-6 references a restricted data-pointer, either identifier-5
*> shall reference a data-pointer restricted to the same type ...", so a RESTRICTED sender (PRT, restricted to
*> TT: 13.18.60.4 GR23) cannot be stored into an UNRESTRICTED receiver, because that receiver could then be
*> rebased over storage of another type. The receiver is PQ, subordinate to the strongly-typed group GRP that the
*> INITIALIZE names, so the diagnostic has to name the statement and PQ as well as PRT (14.9.20.4 GR4 makes the
*> store "SET receiving-operand TO sending-operand").
*> cite.py: OK  14.9.39.3 19)  /  OK  13.18.60.4 23)  /  OK  14.9.20.4 4)
*> Refused COBOL0869 at every edition that has TYPEDEF; below 2002 the whole family draws the introduction gate.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3966N2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TT TYPEDEF STRONG.
   05 TT-A PIC X(4).
01 PTR-T TYPEDEF USAGE POINTER TO TT.
01 GT TYPEDEF STRONG.
   05 PQ USAGE POINTER.
01 GRP TYPE GT.
01 PRT TYPE PTR-T.
PROCEDURE DIVISION.
MAIN-P.
    INITIALIZE GRP REPLACING DATA-POINTER DATA BY PRT
    STOP RUN.
