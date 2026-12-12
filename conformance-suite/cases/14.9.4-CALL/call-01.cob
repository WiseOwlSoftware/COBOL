      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4509_call_containing_program_by_name
      *> rules: [FMT-14.9.4.2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB4509 - CALL Format 2 with the bracket omitted:
      *> "CALL program-prototype-name-1", spelled like identifier-1.
      *> 8.4.6.8 (cite.py --check 8.4.6.8 -> OK): a program-prototype-
      *> name referenced in a source element is "the program-name of a
      *> containing program definition" or one REPOSITORY declares, so
      *> the nested PPNB may CALL PPNA by its name with no REPOSITORY
      *> paragraph. 14.9.4.4 GR3 (OK 14.9.4.4 3)): "If neither
      *> identifier-1 nor literal-1 is specified, program-prototype-
      *> name-1 determines the externalized program-name of the program
      *> being called". ISO/IEC 1989:2002 introduced program-prototype-
      *> names (its 8.4.5.7 carries the same sentence); at COBOL-85 the
      *> same source is refused (pb4509-call-containing-name-85).
      *> DERIVATION:
      *>   PPNA (RECURSIVE, 11.10.4 GR4) runs first: N=1, so it CALLs
      *>     the nested PPNB.
      *>   PPNB displays IN PPNB and CALLs PPNA by name: a second
      *>     activation of PPNA. N is working storage, shared by both
      *>     activations: N=2, so PPNA displays PPNA N=2 and returns.
      *>   PPNB displays PPNB DONE and returns; the first PPNA
      *>     activation displays PPNA END N=2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPNA IS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO N
           DISPLAY "PPNA N=" N
           IF N = 1
               CALL "PPNB"
               DISPLAY "PPNA END N=" N
           END-IF
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPNB.
       PROCEDURE DIVISION.
       P.
           DISPLAY "IN PPNB"
           CALL PPNA
           DISPLAY "PPNB DONE"
           GOBACK.
       END PROGRAM PPNB.
       END PROGRAM PPNA.
      *>--- test
      *> id: pb4160-verb-phrase-diagnostics-name-the-phrase
      *> rules: [FMT-14.9.4.2, FMT-14.9.12.2, FMT-14.9.22.2, FMT-14.9.26.2, FMT-14.9.30.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4160. Each statement below breaks a rule of its
      *> verb's general format (14.9.12.2 DIVIDE Formats 3-5 print
      *> GIVING, 14.9.26.2 MULTIPLY Format 2 prints one BY operand,
      *> 14.9.30.2 READ prints KEY only for the random read,
      *> 14.9.41.2 START, 14.9.51.2 WRITE, 14.9.22.2 INSPECT, and
      *> CALL Format 1 admits no BY VALUE), and each diagnostic must
      *> name the PHRASE it is about as the programmer wrote it.
      *> Before the repair about forty opened with the verb and an
      *> ellipsis (CALL ... USING BY VALUE, READ ... KEY IS), which
      *> the console renders as "CALL . USING BY VALUE": a statement
      *> nobody wrote. The conformance suite's refusal test checks
      *> the RENDERED text of every negative test for that opening,
      *> so this program is the net for the procedure-division
      *> binders.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4160P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "sqf" ORGANIZATION IS SEQUENTIAL.
           SELECT LSF ASSIGN TO "lsf" ORGANIZATION IS LINE SEQUENTIAL.
           SELECT RLF ASSIGN TO "rlf" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQR PIC X(4).
       FD LSF.
       01 LSR PIC X(4).
       FD RLF.
       01 RLR PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 N PIC 9(4).
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 Q PIC 9(4).
       01 R PIC 9(4).
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
           CALL "X" USING BY VALUE 3.
           INSPECT W TALLYING N FOR FIRST "A".
           INSPECT W REPLACING TRAILING "A" BY "B".
           DIVIDE A BY B.
           DIVIDE A INTO B REMAINDER R.
           DIVIDE A INTO B GIVING Q R REMAINDER C.
           MULTIPLY A BY B C GIVING Q.
           READ SQF KEY IS SQR.
           READ LSF KEY IS LSR.
           START RLF KEY = RK WITH LENGTH 3.
           WRITE SQR AFTER ADVANCING PAGE AT END-OF-PAGE CONTINUE.
           STOP RUN.
      *>--- test
      *> id: pb6608-pointer-call-outermost-85
      *> rules: [GR-13.18.60.4-24, GR-14.9.4.4-3]
      *> portable: unverified
      *>---
      *> The program-pointer a CALL may hold the location of a program
      *> in (ISO §2023:13.18.60.4 GR24, §2023:14.9.4.4 GR3) entered the
      *> standard in 2002: the 1985 USAGE clause has no PROGRAM-POINTER
      *> phrase, so at 85 the data description entry is refused, and no
      *> pointer CALL of the 2002 witness pb6608_pointer_call_outermost
      *> exists to run. Fails if 85 accepts the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6608N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ENTRY "PB6608N".
           STOP RUN.
      *>--- test
      *> id: pb6608_pointer_call_outermost
      *> rules: [GR-13.18.60.4-24, GR-14.9.4.4-3, GR-8.4.3.13.4-2, SR-8.4.6.3-1, SR-8.4.6.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.60.4 GR24: "For a COBOL program, the address is
      *> for an outermost program." §2023:8.4.3.13.4 GR2: "For a COBOL
      *> program, the address is that of the outermost program identified
      *> by the externalized program-name in its PROGRAM-ID paragraph."
      *> §2023:14.9.4.4 GR3: "If identifier-1 references a program-pointer
      *> data item, the data item referenced by identifier-1 contains the
      *> location of the program being called."
      *> So SET P TO ENTRY "PB6608W" addresses the OUTERMOST PB6608W, and
      *> CALL P runs it, although PB6608M also contains a program named
      *> PB6608W (§2023:8.4.6.3 SR1 gives a contained program the name of
      *> another outermost program, SR3). A CALL "PB6608W" by NAME from
      *> PB6608M is located by its scope: SR1 makes the contained program
      *> visible in its container, so that CALL runs the contained one.
      *> Fails if the pointer's held name is re-resolved through the
      *> caller's scope (the first line shows CONTAINED; kb/Work PB6608),
      *> or if the call by name skips the scope (the second shows
      *> OUTERMOST). The third line repeats the pointer call after the
      *> call by name, so a cached instance cannot stand in for either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6608M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET P TO ENTRY "PB6608W".
           CALL P.
           CALL "PB6608W".
           CALL P.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6608W.
       PROCEDURE DIVISION.
           DISPLAY "CONTAINED PB6608W".
           GOBACK.
       END PROGRAM PB6608W.
       END PROGRAM PB6608M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6608W.
       PROCEDURE DIVISION.
           DISPLAY "OUTERMOST PB6608W".
           GOBACK.
       END PROGRAM PB6608W.
      *>--- test
      *> id: pb2659_call_resources_recursion
      *> rules: [GR-14.9.4.4-3, DOC-A.1-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB2659 - ISO 14.9.4.4 GR3 c): "If the program is
      *> located but the resources necessary to execute the program
      *> are not available, the EC-PROGRAM-RESOURCES exception
      *> condition is set to exist, the program call is not
      *> successful, and execution continues as specified in General
      *> rule 3h. The runtime resources that are checked in order to
      *> determine the availability of the called program for
      *> execution are defined by the implementor."
      *> Annex A.1 item 14 (docs/CONFORMANCE.md DOC-A.1-14): the one
      *> resource checked is the stack the activation needs, and a
      *> minimal RECURSIVE program reaches about 100,000 activations
      *> before the check fails.
      *> ISO 8.6.6: "A recursive program may call itself directly or
      *> indirectly." This one CALLs itself with no end:
      *> - every activation the stack can hold runs, so the depth
      *>   passes 50,000 (before PB2659 a CLR stack overflow killed
      *>   the process at a depth of about 250, with no exception
      *>   condition at all);
      *> - the one CALL the stack cannot hold is not successful:
      *>   GR3 h) item 1 runs its ON EXCEPTION phrase, and the last
      *>   exception status is EC-PROGRAM-RESOURCES because checking
      *>   for it is enabled (14.6.13.1.1);
      *> - every other CALL was successful, so GR3 i) ignores its ON
      *>   EXCEPTION phrase and each activation returns normally: the
      *>   phrase runs once and UNWOUND prints once, at the top.
      *> Fails if the process dies (no output), the depth is shallow,
      *> the status names another condition, or the phrase runs
      *> twice.
       >>TURN EC-PROGRAM-RESOURCES CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2659RES RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LEVEL     PIC 9(9) VALUE 0.
       01 MAX-LEVEL PIC 9(9) VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO LEVEL
           IF LEVEL > MAX-LEVEL
               MOVE LEVEL TO MAX-LEVEL
           END-IF
           CALL "PB2659RES"
               ON EXCEPTION
                   DISPLAY "ON EXCEPTION " FUNCTION EXCEPTION-STATUS
           END-CALL
           SUBTRACT 1 FROM LEVEL
           IF LEVEL = 0
               IF MAX-LEVEL > 50000
                   DISPLAY "DEPTH OVER 50000"
               ELSE
                   DISPLAY "DEPTH ONLY " MAX-LEVEL
               END-IF
               DISPLAY "UNWOUND"
           END-IF
           GOBACK.
       END PROGRAM PB2659RES.
      *>--- test
      *> id: pb131_gr5_transitivity
      *> rules: [GR-14.9.4.4-5, 1985-GR-X.5.2.4-12]
      *> accept: [85]
      *>---
      *> kb/Work PB131 - ISO 14.9.4.4 GR5 (FORMAT 1): BY CONTENT and BY REFERENCE are TRANSITIVE across
      *> the parameters that follow them until another BY CONTENT or BY REFERENCE phrase; BY REFERENCE is
      *> assumed before the first phrase. Bare B rides the preceding BY CONTENT (callee's store invisible),
      *> bare D rides the preceding BY REFERENCE (store visible). Expected values derived from 14.2.3
      *> GR8/GR9: reference formals alias the argument, content formals are detached copies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB131GR5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 1.
       01 B PIC 9(4) VALUE 2.
       01 C PIC 9(4) VALUE 3.
       01 D PIC 9(4) VALUE 4.
       01  A-E PIC ZZZ9.
       01  B-E PIC ZZZ9.
       01  C-E PIC ZZZ9.
       01  D-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB131GR5S" USING BY CONTENT A B BY REFERENCE C D
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY "A=" A-E " B=" B-E " C=" C-E " D=" D-E
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB131GR5S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC 9(4).
       01 LB PIC 9(4).
       01 LC PIC 9(4).
       01 LD PIC 9(4).
       PROCEDURE DIVISION USING LA LB LC LD.
       P.
           ADD 10 TO LA.
           ADD 10 TO LB.
           ADD 10 TO LC.
           ADD 10 TO LD.
           EXIT PROGRAM.
       END PROGRAM PB131GR5S.
       END PROGRAM PB131GR5.
      *>--- test
      *> id: pb5129-call-function-identifier-85
      *> rules: [GR-14.9.4.4-8]
      *>---
      *> kb/Work PB5129 - X3.23-1985 Amendment 1 adds to the CALL
      *> statement "Identifier-2 must not be a function-identifier." (X
      *> 5.2.3 SR4), and identifier-2 is the operand of both USING
      *> phrases (X 5.2.2). So at 85 the BY CONTENT function argument is
      *> refused with COBOL0900 (construct call-function-identifier-
      *> argument-2002); from 2002 it is identifier-2 (14.9.4.4 GR8),
      *> pb5129_call_by_content_function_identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5129N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB5129T" USING BY CONTENT FUNCTION UPPER-CASE (WS-A).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5129T.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LS-ARG              PIC X(4).
       PROCEDURE DIVISION USING LS-ARG.
       SUB-PARA.
           DISPLAY "[" LS-ARG "]".
           EXIT PROGRAM.
       END PROGRAM PB5129T.
       END PROGRAM PB5129N.
      *>--- test
      *> id: pb5129_call_by_content_function_identifier
      *> rules: [GR-14.9.4.4-8, FMT-14.9.4.2]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB5129 - from ISO/IEC 1989:2002 a function-identifier is
      *> a CALL USING BY CONTENT argument: Format 1 prints BY CONTENT
      *> { identifier-2 } ... (14.9.4.2), 14.9.4.4 GR8: "An argument that
      *> consists merely of a single identifier or literal is regarded
      *> as an identifier or literal", and no rule bars a function there
      *> (14.9.4.3 SR3 bars it BY REFERENCE only). X3.23-1985 Amendment 1
      *> says "Identifier-2 must not be a function-identifier." (X 5.2.3
      *> SR4); its refusal is pb5129-call-function-identifier-85.
      *> DERIVATION (WS-A = "abcd"): the first CALL passes the values of
      *> UPPER-CASE(WS-A) = ABCD and, keyword-less after BY CONTENT (GR5
      *> carries the mode), REVERSE(WS-A) = dcba; the second passes WS-A
      *> and UPPER-CASE(WS-A). The callee stores into its first formal,
      *> which BY CONTENT never carries back, so WS-A stays abcd.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5129C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB5129S" USING BY CONTENT FUNCTION UPPER-CASE (WS-A)
               FUNCTION REVERSE (WS-A).
           CALL "PB5129S" USING BY CONTENT WS-A
               FUNCTION UPPER-CASE (WS-A).
           DISPLAY "WS-A [" WS-A "]".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5129S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LS-ARG              PIC X(4).
       01  LS-TWO              PIC X(4).
       PROCEDURE DIVISION USING LS-ARG LS-TWO.
       SUB-PARA.
           DISPLAY "[" LS-ARG "][" LS-TWO "]".
           MOVE "ZZZZ" TO LS-ARG.
           GOBACK.
       END PROGRAM PB5129S.
       END PROGRAM PB5129C.
      *>--- test
      *> id: pb3227_contained_own_name_shares_storage
      *> rules: [GR-14.9.4.4-9, GR-14.2.3-8]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3227, review R1-1. ISO 8.4.6.8: "Program-prototype-names referenced within a source element shall be
      *> either the program-name of a containing program definition or a program-prototype-name declared in the
      *> REPOSITORY paragraph", so INNERP's bare "CALL INNERP" names a program-prototype-name of INNERP itself: Format 2
      *> (14.9.4.2, the AS phrase omitted). GR9 a) 1. passes the keyword-less NUM BY REFERENCE to the BY REFERENCE
      *> formals A and B, whatever BY CONTENT an earlier argument wrote, and 14.2.3 GR8 makes each formal occupy NUM's
      *> storage area: the store through AX is B's value at once, so the second activation displays B: 5678.
      *> Why it can fail: NUM is OUTERP's GLOBAL item, so OUTERP claims its shared storage from its scan of INNERP's
      *> CALLs. That scan judged the target word in OUTERP's prototype scope, which holds OUTERP's name but not INNERP's,
      *> took the CALL for Format 1 (BY CONTENT carried) and claimed nothing; INNERP's CALL bind still passed NUM BY
      *> REFERENCE, so A and B each held a private copy and B displayed the old 1234.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM PIC 9(4) VALUE 1234 GLOBAL.
       01 N PIC 9(4) BINARY VALUE 7 GLOBAL.
       PROCEDURE DIVISION.
           CALL "INNERP" USING BY CONTENT N NUM NUM
           DISPLAY "AFTER: " NUM
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP IS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 C PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING C A B.
           ADD 1 TO DEPTH
           IF DEPTH = 1
               CALL INNERP USING BY CONTENT N NUM NUM
               DISPLAY "INNER AFTER: " NUM
           ELSE
               MOVE "5678" TO AX
               DISPLAY "B: " B
           END-IF
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
      *>--- test
      *> id: pb4509-call-containing-name-85
      *> rules: [SR-14.9.4.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4509 - at COBOL-85 a nested program's CALL of its
      *> containing program BY NAME is refused. COBOL-85 has no
      *> program-prototype-names (ISO/IEC 1989:2002 introduced them,
      *> its 8.4.5.7; the 2023 8.4.6.8), so the word after CALL is
      *> identifier-1, and 14.9.4.3 SR1 (cite.py --check 14.9.4.3 ->
      *> OK 1)): "Identifier-1 shall be defined as an alphanumeric,
      *> national, or program-pointer data item". No data item PPNO
      *> exists, so the reference identifies nothing (8.4.2.1):
      *> COBOL1639 at 85. From 2002 the same CALL is Format 2 and is
      *> accepted (pb4509_call_containing_program_by_name). The
      *> compiler took it as a prototype CALL at 85 and compiled it
      *> clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPNO.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PPNI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPNI.
       PROCEDURE DIVISION.
       P.
           CALL PPNO.
           EXIT PROGRAM.
       END PROGRAM PPNI.
       END PROGRAM PPNO.
      *>--- test
      *> id: pb5240_call_function_program_pointer
      *> rules: [SR-14.9.4.3-1, GR-14.9.4.4-3]
      *> accept: [2002, 2014, 2023]
      *>---
      *> CALL identifier-1 where identifier-1 is a user-defined
      *> function-identifier whose RETURNING item is USAGE PROGRAM-
      *> POINTER (kb/Work PB5240, review R1-1). The result temporary
      *> has the returning item's category (8.4.3.2.4 GR1), so it is
      *> the program-pointer data item 14.9.4.3 SR1 admits, and
      *> 14.9.4.4 GR3 b) makes the program called the one whose
      *> location it holds. GETP returns a pointer to PCFPB, never to
      *> a program named by its image: the call reaches PCFPB once per
      *> CALL, and its WORKING-STORAGE count shows 1 then 2.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PCFPGETP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION RETURNING RP.
           SET RP TO ENTRY "PCFPB".
           GOBACK.
       END FUNCTION PCFPGETP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCFPMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PCFPGETP.
       PROCEDURE DIVISION.
           CALL FUNCTION PCFPGETP.
           CALL FUNCTION PCFPGETP.
           DISPLAY "PCFP DONE".
           GOBACK.
       END PROGRAM PCFPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCFPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-X REDEFINES CNT PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT.
           DISPLAY "PCFPB CALL " CNT-X.
           GOBACK.
       END PROGRAM PCFPB.
      *>--- test
      *> id: pb4305-call-using-level-05-group-at-85
      *> rules: [SR-14.9.4.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_call_using_level_05_group_2002. COBOL-85 required a
      *>   CALL argument to be elementary or at level 01 or 77 (2002
      *>   Annex F.2 item 10). H is a level-05 group. Expected:
      *>   COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 H.
               10 H1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB4305NCS" USING H
           STOP RUN.
