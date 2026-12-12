*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-refused-initialize-replacing-literal
*> rules: [SR-14.9.20.3-3]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.20.3 SR3: "For each DATA-POINTER, FUNCTION-POINTER, MESSAGE-TAG, OBJECT-REFERENCE, or PROGRAM-
      *> POINTER phrase specified as the category-name in the REPLACING phrase, identifier-2 shall be specified"
      *> (cite.py --check 14.9.20.3 OK, SR 3.)
      *> REPLACING MESSAGE-TAG DATA BY a literal: identifier-2 is not specified.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDINITIALIZEREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE T REPLACING MESSAGE-TAG DATA BY "X"
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDINITIALIZEREP.
*>--- test
*> id: pb415-initialize-replacing-pointer-literal
*> rules: [SR-14.9.20.3-3]
*> portable: unverified
*>---
*> kb/Work PB415 — ISO 14.9.20.3 SR3: "For each DATA-POINTER, FUNCTION-POINTER, MESSAGE-TAG,
*> OBJECT-REFERENCE, or PROGRAM-POINTER phrase specified as the category-name in the REPLACING phrase,
*> identifier-2 shall be specified." literal-1 is what the rule excludes, and 14.9.20.4 GR4 says why: for
*> exactly those five categories "the implicit statement is: SET receiving-operand TO sending-operand", and
*> no format of the SET statement (14.9.39) admits a literal as its sending operand.
*> The rule was UNREACHABLE before PB415 — the five category-names could not be spelled at all, so the
*> inventory row SR-14.9.20.3-3 stood NOT-IMPLEMENTED with no program able to demonstrate it either way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415NLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE P1 REPLACING DATA-POINTER DATA BY "ZZZZ".
           STOP RUN.
*>--- test
*> id: pb415_initialize_function_pointer
*> rules: [SR-14.9.20.3-3, SR-14.9.20.3-8, GR-14.9.20.4-2, GR-14.9.20.4-4, GR-14.9.20.4-5, GR-14.9.20.4-6, FMT-14.9.20.2]
*> accept: [2014]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBF415D.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC 9(9).
       01 L-RES PIC 9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
       F-MAIN.
           COMPUTE L-RES = L-ARG * 2
           GOBACK.
       END FUNCTION PBF415D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415FP.
      *> kb/Work PB415 — the COBOL-2014 INITIALIZE category-name FUNCTION-POINTER (ISO §2023:14.9.20.2), at its own
      *> introduction edition. §2023:8.9 reserves FUNCTION-POINTER from 2014, which is the same edition that
      *> introduced the USAGE FUNCTION-POINTER category (§2023:13.18.60); below 2014 the word is refused
      *> COBOL0900 by the initialize-category-2014 construct row.
      *>
      *> ⛔ FUNCTION-POINTER IS THE ASYMMETRIC ONE, AND THE ASYMMETRY IS THE PRINTED STANDARD (PB418 verified it
      *> against the licensed PDF at folio 639): §2023:14.9.20.4 GR4's SET-form list, GR6a1's sender list and GR6c's
      *> fill table all name function-pointer, and GR5c1a alone does NOT. With §2023:13.18.63.3 SR9 forbidding a VALUE
      *> clause on a FUNCTION-POINTER item, GR5c1b and GR5c1c are false too — so a function-pointer is NOT a
      *> receiving-operand under the VALUE phrase, and IS one under REPLACING (GR5c2), DEFAULT (GR5c3) and the
      *> bare form (GR5c4).
      *>
      *> EXPECTED, DERIVED FROM THE RULES ABOVE AND WRITTEN DOWN BEFORE THE RUN:
      *>   1[SET]   REPLACING FUNCTION-POINTER … BY FP1 qualifies FP2 through GR5c2 and GR6b gives it FP1 —
      *>            the implicit `SET FP2 TO FP1` of GR4. Before PB415 the category-name did not parse.
      *>   1B[SAME] the receiver holds exactly identifier-2's value.
      *>   2[SET]   ⛔ ALL TO VALUE leaves it ALONE — GR5c1a omits function-pointer, so the item is not a
      *>            receiving-operand under the VALUE phrase and keeps line 1's value. This is the one line that
      *>            would flip if the GR5c1a list were "evened up" with GR6a1's.
      *>   3[NULL]  the BARE form (GR5c4) does reach it, and GR6c's fill table gives the predefined address NULL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBF415D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP1 USAGE FUNCTION-POINTER TO PBF415D.
       01 FP2 USAGE FUNCTION-POINTER TO PBF415D.
       PROCEDURE DIVISION.
       MAIN.
           SET FP1 TO ADDRESS OF FUNCTION PBF415D
           SET FP2 TO NULL
           INITIALIZE FP2 REPLACING FUNCTION-POINTER DATA BY FP1
           IF FP2 = NULL THEN DISPLAY "1[NULL]" ELSE DISPLAY "1[SET]" END-IF
           IF FP2 = FP1 THEN DISPLAY "1B[SAME]" ELSE DISPLAY "1B[OTHER]" END-IF

           INITIALIZE FP2 ALL TO VALUE
           IF FP2 = NULL THEN DISPLAY "2[NULL]" ELSE DISPLAY "2[SET]" END-IF

           INITIALIZE FP2
           IF FP2 = NULL THEN DISPLAY "3[NULL]" ELSE DISPLAY "3[SET]" END-IF
           GOBACK.
       END PROGRAM PB415FP.
*>--- test
*> id: pb415_initialize_replacing_set_form
*> rules: [SR-14.9.20.3-3, SR-14.9.20.3-8, GR-14.9.20.4-2, GR-14.9.20.4-5, GR-14.9.20.4-6, FMT-14.9.20.2]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415SETF.
      *> kb/Work PB415 — ISO §2023:14.9.20.4 GR4 + GR6b: the implicit SET whose sending-operand is identifier-2.
      *>
      *> GR4: "If the category of a receiving-operand is data-pointer, function-pointer, message-tag,
      *> object-reference, or program-pointer, the implicit statement is: SET receiving-operand TO
      *> sending-operand". GR6b: "If the data item does not qualify as a receiving-operand because of the VALUE
      *> phrase, but does qualify because of the REPLACING phrase, the sending-operand is the literal-1 or
      *> identifier-2 associated with the category specified in the REPLACING phrase."
      *>
      *> ⛔ THIS ARM WAS STAGED LOUD BY kb/Work PB418 AND IS LIVE HERE. GR6a1/GR6a2 and every pointer row of
      *> GR6c's fill table give the PREDEFINED NULL; GR6b does not, and writing NULL under REPLACING would be a
      *> WRONG answer rather than a missing one. It was unreachable because `initializeCategory` could not spell
      *> DATA-POINTER / PROGRAM-POINTER / OBJECT-REFERENCE at all — PB415's grammar row.
      *> §2023:14.9.20.3 SR3 is what makes identifier-2 the only sender here: "For each DATA-POINTER,
      *> FUNCTION-POINTER, MESSAGE-TAG, OBJECT-REFERENCE, or PROGRAM-POINTER phrase specified as the
      *> category-name in the REPLACING phrase, identifier-2 shall be specified" (the negative witness for
      *> literal-1 is conformance-suite/cases/14.9.20-INITIALIZE/pb415-initialize-replacing-pointer-literal).
      *>
      *> EXPECTED, DERIVED FROM THE RULES ABOVE AND WRITTEN DOWN BEFORE THE RUN:
      *>   1[SET]   P1 is nulled, then REPLACING DATA-POINTER … BY SRC qualifies it through GR5c2 and GR6b
      *>            gives it SRC's address — NOT NULL. Before PB415 this statement did not parse.
      *>   1B[SAME] the same store, compared against the sender: GR6b's sending-operand IS identifier-2, so the
      *>            receiver holds exactly SRC (§2023:8.4.3.10.4 makes two pointers equal when they address the same
      *>            item).
      *>   2[SET]   the same for USAGE PROGRAM-POINTER, whose sender PPSRC was SET TO ENTRY "PB415SUB".
      *>   3[SET]   the same for USAGE OBJECT REFERENCE (GR4's SET form covers object-reference too).
      *>   4[NULL]  CONTROL — ALL TO VALUE over the same receiver takes GR5c1a/GR6a1 instead and nulls it, so
      *>            line 1 is evidence about GR6b and not about the SET machinery in general.
      *>   5[SET|QQQ] a group receiver: the STRONG-typedef pointer member takes SRC through GR5c2/GR6b, and the
      *>            alphanumeric member names no category in the phrase, so GR5c leaves it unchanged.
      *>   6[NULL]  CONTROL IN THE OPPOSITE DIRECTION — REPLACING ALPHANUMERIC names a category the pointer is
      *>            not, so the pointer is not a receiving-operand at all and keeps the NULL it was given.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB415CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TGT-A PIC X(4) VALUE "ABCD".
       01 SRC   USAGE POINTER.
       01 P1    USAGE POINTER.
       01 PPSRC USAGE PROGRAM-POINTER.
       01 PP    USAGE PROGRAM-POINTER.
       01 OSRC  USAGE OBJECT REFERENCE PB415CL.
       01 O1    USAGE OBJECT REFERENCE PB415CL.
      *> §2023:13.18.60.3 SR14 lets a USAGE POINTER item stand below level 01 only under a STRONG type declaration.
       01 PB415T IS TYPEDEF STRONG.
           05 TP-P USAGE POINTER.
           05 TP-X PIC X(3).
       01 GV TYPE PB415T.
       PROCEDURE DIVISION.
       MAIN.
           SET SRC TO ADDRESS OF TGT-A
           SET P1 TO NULL
           INITIALIZE P1 REPLACING DATA-POINTER DATA BY SRC
           IF P1 = NULL THEN DISPLAY "1[NULL]" ELSE DISPLAY "1[SET]" END-IF
           IF P1 = SRC THEN DISPLAY "1B[SAME]" ELSE DISPLAY "1B[OTHER]" END-IF

           SET PPSRC TO ENTRY "PB415SUB"
           SET PP TO NULL
           INITIALIZE PP REPLACING PROGRAM-POINTER DATA BY PPSRC
           IF PP = NULL THEN DISPLAY "2[NULL]" ELSE DISPLAY "2[SET]" END-IF

           INVOKE PB415CL "NEW" RETURNING OSRC
           SET O1 TO NULL
           INITIALIZE O1 REPLACING OBJECT-REFERENCE DATA BY OSRC
           IF O1 = NULL THEN DISPLAY "3[NULL]" ELSE DISPLAY "3[SET]" END-IF

           INITIALIZE P1 ALL TO VALUE
           IF P1 = NULL THEN DISPLAY "4[NULL]" ELSE DISPLAY "4[SET]" END-IF

           SET TP-P OF GV TO NULL
           MOVE "QQQ" TO TP-X OF GV
           INITIALIZE GV REPLACING DATA-POINTER DATA BY SRC
           IF TP-P OF GV = NULL
               THEN DISPLAY "5[NULL|" TP-X OF GV "]"
               ELSE DISPLAY "5[SET|" TP-X OF GV "]"
           END-IF

           SET P1 TO NULL
           INITIALIZE P1 REPLACING ALPHANUMERIC DATA BY "ZZZZ"
           IF P1 = NULL THEN DISPLAY "6[NULL]" ELSE DISPLAY "6[SET]" END-IF
           GOBACK.
       END PROGRAM PB415SETF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415SUB.
       PROCEDURE DIVISION.
       S-MAIN.
           CONTINUE.
       END PROGRAM PB415SUB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB415CL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       M-MAIN.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS PB415CL.
*>--- test
*> id: message-tag-refused-initialize-replacing-numeric
*> rules: [SR-14.9.20.3-4]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.20.3 SR4: "For each of the categories data-pointer, function-pointer, message-tag, object-
      *> reference, and program-pointer specified in the REPLACING phrase, a SET statement with identifier-2 as
      *> the sending operand and an item of the specified category as the receiving operand shall be valid."
      *> (cite.py --check 14.9.20.3 OK, SR 4.)
      *> REPLACING MESSAGE-TAG DATA BY a numeric item: SET T TO N is not valid.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDINITIALIZEREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE T REPLACING MESSAGE-TAG DATA BY N
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDINITIALIZEREP.
*>--- test
*> id: pb416-initialize-replacing-numeric-to-alphabetic
*> rules: [SR-14.9.20.3-4]
*> portable: unverified
*>---
*> kb/Work PB416 — ISO 14.9.20.3 SR4, second paragraph: "For each of the other categories specified in the
*> REPLACING phrase, a MOVE statement with identifier-2 or literal-1 as the sending item and an item of the
*> specified category as the receiving operand shall be valid." 14.9.20.4 GR4 is what makes it a rule about
*> INITIALIZE — the implicit statements ARE MOVEs.
*> 14.9.25.3 Table 16 marks the Numeric/Integer row against the Alphabetic column "No", so
*> `MOVE 5 TO <an item of category ALPHABETIC>` is not a valid MOVE and the REPLACING pair is refused. The
*> receiving operand of that hypothetical MOVE is the CATEGORY the phrase names, not any item G happens to
*> contain, so the rule is decided over the phrase alone.
*> Measured before PB416: this compiled clean and STORED, leaving a PIC A(4) item holding "5   " — a value no
*> conforming program can produce, and one a later class-ALPHABETIC test on the item reads as false. The
*> explicit-MOVE form of the same cell was already COBOL0819; the two now ask ONE screen (MoveTable16).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416NNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 AB PIC A(4) VALUE "wxyz".
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING ALPHABETIC DATA BY 5.
           STOP RUN.
*>--- test
*> id: pb3817-initialize-replacing-restricted-data-pointer
*> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, GR-13.18.60.4-23, SR-14.9.39.3-19]
*> portable: unverified
*>---
      *> kb/Work PB3817 - the data-pointer sibling of pb3817-initialize-replacing-restricted-program-pointer.
      *> 14.9.20.4 GR4 makes the REPLACING store of a data-pointer "SET receiving-operand TO sending-operand";
      *> 14.9.39.3 SR19 holds that SET ("If identifier-5 references a restricted data-pointer, identifier-6 shall be
      *> the predefined address NULL or shall reference a data-pointer restricted to the same type") and 13.18.60.4
      *> GR23 ("A restricted data-pointer shall contain only the predefined address NULL or the address of a data
      *> item of the specified type"). PR is restricted to TT; PU is an unrestricted data-pointer, so INITIALIZE
      *> would store an address of unknown type into it.
      *> cite.py: OK  14.9.39.3 19)  /  OK  13.18.60.4 23)
      *> Refused COBOL0869 (pointer-operand-shape, the code the Format-7 route reports SR19 under) at every edition
      *> that has TYPEDEF; below 2002 the whole family draws the introduction gate instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3817N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-A PIC X(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TT.
       01 PR TYPE PTR-T.
       01 PU USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE PR REPLACING DATA-POINTER DATA BY PU
           STOP RUN.
       END PROGRAM PB3817N3.
*>--- test
*> id: pb3817-initialize-replacing-restricted-program-pointer
*> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, GR-13.18.60.4-25, SR-14.9.39.3-22]
*> portable: unverified
*>---
      *> kb/Work PB3817 - ISO 14.9.20.4 GR4: "If the category of a receiving-operand is data-pointer, function-pointer,
      *> message-tag, object-reference, or program-pointer, the implicit statement is: SET receiving-operand TO
      *> sending-operand". Each program-pointer INITIALIZE reaches is therefore a SET receiver, and 13.18.60.4 GR25
      *> ("A restricted program-pointer shall contain only the predefined address NULL or the address of a program
      *> with the same signature as that identified by the specified program-prototype-name") and 14.9.39.3 SR22
      *> ("If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined address
      *> NULL or shall reference a program-pointer and the program-prototypes associated with identifier-7 and
      *> identifier-8 shall have the same signature") hold it. PU is unrestricted, so it is associated with no
      *> program-prototype; the restricted GT-R would be handed an address GR25 forbids it to contain.
      *> cite.py: OK  13.18.60.4 25)  /  OK  14.9.39.3 22)  /  OK  14.9.20.4 4)
      *> GT-U, the group's FIRST program-pointer, is unrestricted and a valid receiver; the refusal is asked of the
      *> SECOND, restricted one, so a check made only of the first receiver (or of the phrase) would pass this.
      *> Refused COBOL1959 (prototype-pointer-signature) at every edition that has the program-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT3817N IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT3817N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3817N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT3817N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT3817N.
       01 GT IS TYPEDEF STRONG.
          05 GT-U USAGE PROGRAM-POINTER.
          05 GT-R TYPE PPT.
       01 GP TYPE GT.
       01 PU USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE GP REPLACING PROGRAM-POINTER DATA BY PU
           STOP RUN.
       END PROGRAM PB3817N1.
*>--- test
*> id: pb3817-initialize-replacing-restricted-function-pointer
*> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, GR-13.18.60.4-26, SR-14.9.39.3-20]
*> portable: unverified
*>---
      *> kb/Work PB3817 - the function-pointer sibling of pb3817-initialize-replacing-restricted-program-pointer.
      *> 14.9.20.4 GR4 makes the REPLACING store of a function-pointer "SET receiving-operand TO sending-operand",
      *> and 14.9.39.3 SR20 holds that SET: "The function-prototypes associated with identifier-12 and
      *> identifier-13 shall have the same signature". FP2 is associated with FB (one alphanumeric argument) and
      *> FP1 with FA (one numeric argument), so the signatures differ and FP1's value is not one FP2 may hold.
      *> cite.py: OK  14.9.39.3 20)
      *> Function-pointers exist from COBOL-2014 (13.18.60); refused COBOL1959 (prototype-pointer-signature) there
      *> and at 2023.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBFA3817.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC 9(9).
       01 L-RES PIC 9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           GOBACK.
       END FUNCTION PBFA3817.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBFB3817.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC X(2).
       01 L-RES PIC 9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           GOBACK.
       END FUNCTION PBFB3817.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3817N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBFA3817
           FUNCTION PBFB3817.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP1 USAGE FUNCTION-POINTER TO PBFA3817.
       01 FP2 USAGE FUNCTION-POINTER TO PBFB3817.
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP1 TO ADDRESS OF FUNCTION PBFA3817
           INITIALIZE FP2 REPLACING FUNCTION-POINTER DATA BY FP1
           STOP RUN.
       END PROGRAM PB3817N2.
*>--- test
*> id: pb3817_initialize_replacing_restricted_program_pointer
*> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, GR-14.9.20.4-6, GR-13.18.60.4-25, SR-14.9.39.3-22]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB3817 - INITIALIZE ... REPLACING PROGRAM-POINTER DATA BY identifier-2 stores identifier-2 into
      *> every program-pointer of identifier-1, and each store is "SET receiving-operand TO sending-operand"
      *> (ISO 14.9.20.4 GR4), held by 14.9.39.3 SR22 and by 13.18.60.4 GR25 ("A restricted program-pointer shall
      *> contain only the predefined address NULL or the address of a program with the same signature as that
      *> identified by the specified program-prototype-name"). This is the ACCEPTED half: every store below is one
      *> a written SET would admit. The refused half is pb3817-initialize-replacing-restricted-program-pointer.
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   RR-SAME  RP2 and RP1 are restricted to the SAME prototype, so SR22 admits the implicit SET and GR6b
      *>            makes the stored value identifier-2's: RP2 = RP1.
      *>   RR-NULL  REPLACING ... BY NULL is the implicit SET RP2 TO NULL, which GR25 admits into any restricted
      *>            program-pointer, so RP2 = NULL.
      *>   UR-SAME  an UNRESTRICTED receiver takes any program-pointer (SR22's condition is the receiver's
      *>            restriction), here the restricted RP1: UP1 = RP1.
      *>   UU-SAME  unrestricted into unrestricted: UP2 = UP1 (UP1 holds the address SET ... TO ENTRY gave it).
      *>   GRP-BOTH one INITIALIZE of a group holding a restricted AND an unrestricted program-pointer: both are
      *>            receiving operands (GR5c2), the sender is restricted to the receiver's own prototype, so the
      *>            statement is valid for each and both end equal to RP1.
      *>   CALLED 0042 the restriction is not decoration: GT-R of GP still addresses PBT3817, and a CALL through it
      *>            activates that program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT3817 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT3817.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3817OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT3817.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT3817.
       01 RP1 TYPE PPT.
       01 RP2 TYPE PPT.
       01 UP1 USAGE PROGRAM-POINTER.
       01 UP2 USAGE PROGRAM-POINTER.
       01 GT IS TYPEDEF STRONG.
          05 GT-U USAGE PROGRAM-POINTER.
          05 GT-R TYPE PPT.
       01 GP TYPE GT.
       01 WS-N PIC 9(4) VALUE 0042.
       PROCEDURE DIVISION.
       MAIN-P.
           SET RP1 TO ADDRESS OF PROGRAM PBT3817
           INITIALIZE RP2 REPLACING PROGRAM-POINTER DATA BY RP1
           IF RP2 = RP1 THEN DISPLAY "RR-SAME" ELSE DISPLAY "RR-DIFF" END-IF
           INITIALIZE RP2 REPLACING PROGRAM-POINTER DATA BY NULL
           IF RP2 = NULL THEN DISPLAY "RR-NULL" ELSE DISPLAY "RR-NOTNULL" END-IF
           INITIALIZE UP1 REPLACING PROGRAM-POINTER DATA BY RP1
           IF UP1 = RP1 THEN DISPLAY "UR-SAME" ELSE DISPLAY "UR-DIFF" END-IF
           SET UP1 TO ENTRY "PBT3817"
           INITIALIZE UP2 REPLACING PROGRAM-POINTER DATA BY UP1
           IF UP2 = UP1 THEN DISPLAY "UU-SAME" ELSE DISPLAY "UU-DIFF" END-IF
           INITIALIZE GP REPLACING PROGRAM-POINTER DATA BY RP1
           IF GT-U OF GP = RP1 AND GT-R OF GP = RP1 THEN DISPLAY "GRP-BOTH" ELSE DISPLAY "GRP-DIFF" END-IF
           CALL GT-R OF GP USING WS-N
           STOP RUN.
       END PROGRAM PB3817OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT3817.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           DISPLAY "CALLED " L-X
           GOBACK.
       END PROGRAM PBT3817.
*>--- test
*> id: pb3817-initialize-replacing-object-reference-class
*> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> kb/Work PB3817 - the object-reference sibling of pb3817-initialize-replacing-restricted-program-pointer.
      *> 14.9.20.4 GR4 makes the REPLACING store of an object-reference "SET receiving-operand TO sending-operand",
      *> and 14.9.39.3 SR12 a) 2. holds that SET: "if the data item referenced by identifier-3 is described without
      *> an ONLY phrase, the object-class-name specified in the description of the data item referenced by
      *> identifier-4 shall reference the same class or a subclass" of the one identifier-3 names.
      *> cite.py: OK  14.9.39.3 12) a) 2.
      *> RCV is described with PB3817CA and SND with PB3817CB, two unrelated classes (each INHERITS FROM BASE only), so
      *> the implicit SET RCV TO SND is not valid. Before this fix the INITIALIZE passed the binder and died in the
      *> backend as a CS0030 type error on the emitted C#, naming no COBOL rule. The same pair in a written SET was
      *> already refused COBOL0867. Object references exist from COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3817N4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3817CA
           CLASS PB3817CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RCV USAGE OBJECT REFERENCE PB3817CA.
       01 SND USAGE OBJECT REFERENCE PB3817CB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB3817CB "NEW" RETURNING SND
           INITIALIZE RCV REPLACING OBJECT-REFERENCE DATA BY SND
           STOP RUN.
       END PROGRAM PB3817N4.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3817CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       M-MAIN.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS PB3817CA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3817CB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       M-MAIN.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS PB3817CB.
*>--- test
*> id: pb416-initialize-replacing-zero-to-alphabetic
*> rules: [SR-14.9.20.3-4, SR-14.9.25.3-6]
*> portable: unverified
*>---
*> kb/Work PB416 — ISO 14.9.20.3 SR4 again, but reaching a MOVE rule that TABLE 16 CANNOT STATE:
*> 14.9.25.3 SR6, "The figurative constant ZERO shall not be moved to an alphabetic data item."
*> The table cannot be the rule that refuses this, because 8.3.3.6.4 GR4 gives ZERO no fixed category — it is
*> "the numeric value '0', one or more of the boolean character '0', or one or more of the character '0' …
*> depending on context" — so a figurative constant has no Table-16 row at all. SR6 is written precisely to
*> cover what the table cannot, and SR4's "shall be valid" means the WHOLE MOVE statement, not the table alone.
*> ALL ZERO is the same figurative constant (8.3.3.6.2 Format 1 prints ALL as an optional, un-underlined word)
*> and is refused identically; ALL "0" is Format 6's ALL-literal, a DIFFERENT figurative constant that Table 16
*> puts in the Alphanumeric row, which the Alphabetic column admits.
*> Measured before PB416: this compiled clean and stored "0000" into a PIC A(4) item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416NZA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 AB PIC A(4) VALUE "wxyz".
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING ALPHABETIC DATA BY ZERO.
           STOP RUN.
