*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb348-release-from-integer-function
*> rules: [SR-14.9.32.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.32.3 syntax rule 2: "If identifier-1 is a function-identifier, it shall
*> reference an alphanumeric or national function."  FUNCTION LENGTH is an INTEGER function
*> (14.9.32.3 SR2 names the admitted set; 15.2 item 5 defines the integer functions), so it is
*> outside the admitted set at EVERY edition -- the rule is version-invariant and carries no
*> edition qualifier.
*> Until kb/Work PB348 the FROM phrase applied no rule of its own: SequentialIoBinder.WriteSource
*> bound the operand for WRITE, REWRITE and RELEASE alike and INSPECTED NOTHING, and the implicit
*> MOVE 14.9.32.4 GR4 a) makes of the phrase was then constructed in the EMITTER, downstream of
*> every bind-time screen.  This program compiled clean and printed R=[8       ] -- the value moves,
*> which is exactly why an under-reject in this position is invisible in a run.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRTF ASSIGN TO "pb348n1s.tmp".
DATA DIVISION.
FILE SECTION.
SD SRTF.
01 SRT-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-A PIC X(8) VALUE "ABCDEFGH".
01 EOF-FLAG PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN.
    SORT SRTF ON ASCENDING KEY SRT-REC
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN
    STOP RUN.
FEED.
    RELEASE SRT-REC FROM FUNCTION LENGTH(WS-A).
DRAIN.
    PERFORM UNTIL EOF-FLAG = "Y"
        RETURN SRTF RECORD
            AT END MOVE "Y" TO EOF-FLAG
            NOT AT END DISPLAY "R=[" SRT-REC "]"
        END-RETURN
    END-PERFORM.
*>--- test
*> id: pb348-rewrite-from-integer-function
*> rules: [SR-14.9.32.3-2, SR-14.9.35.3-9]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.35.3 syntax rule 9: "If identifier-1 references a function and the FILE phrase
*> is not specified, identifier-1 shall reference an alphanumeric, boolean, or national function."
*> REWRITE's admitted set is the WIDER one -- it admits a BOOLEAN function, where RELEASE
*> (14.9.32.3 SR2) and WRITE (14.9.51.3 SR4) do not -- and REWRITE states no unconditional twin of
*> WRITE's SR4.  That difference is why kb/Work PB348 models the FROM phrase's rules as a ROW PER
*> VERB carrying a SET of admitted categories rather than one "must be alphanumeric" flag: a scalar
*> column here would REJECT LEGAL SOURCE on this arm (feedback_model_the_rule_shape_not_one_case).
*> FUNCTION LENGTH is an integer function, which is outside even the wider set, so this program is
*> refused at every edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-IO ASSIGN TO "pb348n3.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F-IO.
01 F-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-A PIC X(8) VALUE "ABCDEFGH".
PROCEDURE DIVISION.
MAIN.
    OPEN I-O F-IO
    REWRITE F-REC FROM FUNCTION LENGTH(WS-A)
    CLOSE F-IO
    STOP RUN.
*>--- test
*> id: pb348-write-from-integer-function
*> rules: [SR-14.9.32.3-2, SR-14.9.51.3-4, SR-14.9.51.3-11]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.51.3 syntax rule 4: "If identifier-1 is a function-identifier, it shall
*> reference an alphanumeric or national function."  WRITE states the rule UNCONDITIONALLY -- it is
*> not the FILE-phrase reading (SR10) nor the no-FILE reading (SR11, which admits a boolean function
*> too), so a conforming WRITE ... FROM function-identifier satisfies SR4 and SR11 only inside SR4's
*> narrower set.  FUNCTION LENGTH is an integer function and is outside it.
*> The SIBLING half of kb/Work PB348: WRITE, REWRITE and RELEASE shared ONE operand binder that
*> applied none of the three rules, so fixing RELEASE alone would have left this arm silent
*> (feedback_two_arm_dispatch).  The paired positive is the alphanumeric-function admission pinned
*> by conformance:cases/8.4.3.1-Identifier/pb10_function_identifier_sending.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-OUT ASSIGN TO "pb348n2.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F-OUT.
01 F-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-A PIC X(8) VALUE "ABCDEFGH".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F-OUT
    WRITE F-REC FROM FUNCTION LENGTH(WS-A)
    CLOSE F-OUT
    STOP RUN.
*>--- test
*> id: pb348-release-from-invalid-move-sender
*> rules: [SR-14.9.32.3-3]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.32.3 syntax rule 3: "Identifier-1 or literal-1 shall be valid as a sending
*> operand in a MOVE statement specifying record-name-1 as the receiving operand."  A PIC 9(3)
*> sender into a PIC A(8) receiver is not: 14.9.25.3 SR10 and Table 16 refuse a numeric or
*> numeric-edited sending operand to an alphabetic receiver (COBOL0819).
*> THE DECISIVE PAIR of kb/Work PB348.  Written as `MOVE WS-NUM TO SRT-REC` the compiler drew
*> COBOL0819; written as `RELEASE SRT-REC FROM WS-NUM` -- which 14.9.32.4 GR4 a) makes EXACTLY
*> that MOVE -- it compiled clean and printed R=[123     ].  Same move, opposite verdict, because
*> the implicit move was constructed in the emitter, downstream of every bind-time MOVE screen.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N5.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRTF ASSIGN TO "pb348n5s.tmp".
DATA DIVISION.
FILE SECTION.
SD SRTF.
01 SRT-REC PIC A(8).
WORKING-STORAGE SECTION.
01 WS-NUM PIC 9(3) VALUE 123.
01 EOF-FLAG PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN.
    SORT SRTF ON ASCENDING KEY SRT-REC
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN
    STOP RUN.
FEED.
    RELEASE SRT-REC FROM WS-NUM.
DRAIN.
    PERFORM UNTIL EOF-FLAG = "Y"
        RETURN SRTF RECORD
            AT END MOVE "Y" TO EOF-FLAG
            NOT AT END DISPLAY "R=[" SRT-REC "]"
        END-RETURN
    END-PERFORM.
*>--- test
*> id: pb348_from_into_move_rules_2002
*> rules: [SR-14.9.32.3-3, GR-14.9.32.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.32.4 GR4 a), 14.9.51.4 GR5 a), 14.9.35.4 GR7 a) -- each makes a ... FROM
      *> phrase EXACTLY "MOVE identifier-1 TO record-name-1 according to the rules specified for the
      *> MOVE statement", followed by the same statement without the phrase; 14.9.30.4 GR4 b) and
      *> 14.9.34.4 GR5 b) make ... INTO exactly the reverse move, "according to the rules for the
      *> MOVE statement without the CORRESPONDING phrase".  This program writes each phrase beside the
      *> explicit statement pair it is equivalent to, so the equivalence is what is measured.
      *> DERIVATION -- every expected line follows from the rules above, nothing from the compiler.
      *>  . INTO1 / INTO2: the two records were placed by `WRITE F-REC FROM WS-SEND` and by the
      *>    explicit `MOVE WS-SEND2 TO F-REC` + `WRITE F-REC`.  GR5 a) makes the first pair identical
      *>    to the second, so the file holds WS-SEND then WS-SEND2 in that order, and 14.9.30.4
      *>    GR4 b) hands each back unchanged: BBBbbbbb then AAAaaaaa.
      *>  . RWFROM: `REWRITE F-REC FROM WS-RW` is 14.9.35.4 GR7 a)'s MOVE followed by the REWRITE, and
      *>    14.9.35.4 GR2 replaces the record last read -- the first -- so re-reading the first record
      *>    yields WS-RW: RRRrrrrr.
      *>  . RET lines: `RELEASE SRT-REC FROM WS-SEND` (GR4 a)) and the explicit MOVE+RELEASE pair put
      *>    BBBbbbbb and AAAaaaaa into the sort file, and 14.9.40.4 GR8 a) returns the lower key
      *>    first, so ASCENDING SRT-REC gives AAAaaaaa then BBBbbbbb -- read out through
      *>    `RETURN ... INTO`, 14.9.34.4 GR5 b).
      *> The whole receiving area is displayed inside [ ] so a trailing-blank difference cannot be
      *> trimmed away by the corpus runner's per-line trailing-space normalisation.
      *> kb/Work PB348: every one of these five phrases used to build its implicit MOVE in the
      *> EMITTER, downstream of the bind-time MOVE screens and of the storage facts codegen consumes.
      *> The 2002 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB348P2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb348p2f.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRTF ASSIGN TO "pb348p2s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       SD SRTF.
       01 SRT-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-SEND PIC X(8) VALUE "BBBbbbbb".
       01 WS-SEND2 PIC X(8) VALUE "AAAaaaaa".
       01 WS-RW   PIC X(8) VALUE "RRRrrrrr".
       01 WS-RECV PIC X(8).
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           WRITE F-REC FROM WS-SEND
           MOVE WS-SEND2 TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "INTO1=[" WS-RECV "]"
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "INTO2=[" WS-RECV "]"
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE F-REC FROM WS-RW
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "RWFROM=[" WS-RECV "]"
           CLOSE F
           SORT SRTF ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           GOBACK.
       FEED.
           RELEASE SRT-REC FROM WS-SEND
           MOVE WS-SEND2 TO SRT-REC
           RELEASE SRT-REC.
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD INTO WS-RECV
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "RET=[" WS-RECV "]"
               END-RETURN
           END-PERFORM.
END PROGRAM PB348P2.
*>--- test
*> id: pb348_from_into_move_rules_2014
*> rules: [SR-14.9.32.3-3, GR-14.9.32.4-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.32.4 GR4 a), 14.9.51.4 GR5 a), 14.9.35.4 GR7 a) -- each makes a ... FROM
      *> phrase EXACTLY "MOVE identifier-1 TO record-name-1 according to the rules specified for the
      *> MOVE statement", followed by the same statement without the phrase; 14.9.30.4 GR4 b) and
      *> 14.9.34.4 GR5 b) make ... INTO exactly the reverse move, "according to the rules for the
      *> MOVE statement without the CORRESPONDING phrase".  This program writes each phrase beside the
      *> explicit statement pair it is equivalent to, so the equivalence is what is measured.
      *> DERIVATION -- every expected line follows from the rules above, nothing from the compiler.
      *>  . INTO1 / INTO2: the two records were placed by `WRITE F-REC FROM WS-SEND` and by the
      *>    explicit `MOVE WS-SEND2 TO F-REC` + `WRITE F-REC`.  GR5 a) makes the first pair identical
      *>    to the second, so the file holds WS-SEND then WS-SEND2 in that order, and 14.9.30.4
      *>    GR4 b) hands each back unchanged: BBBbbbbb then AAAaaaaa.
      *>  . RWFROM: `REWRITE F-REC FROM WS-RW` is 14.9.35.4 GR7 a)'s MOVE followed by the REWRITE, and
      *>    14.9.35.4 GR2 replaces the record last read -- the first -- so re-reading the first record
      *>    yields WS-RW: RRRrrrrr.
      *>  . RET lines: `RELEASE SRT-REC FROM WS-SEND` (GR4 a)) and the explicit MOVE+RELEASE pair put
      *>    BBBbbbbb and AAAaaaaa into the sort file, and 14.9.40.4 GR8 a) returns the lower key
      *>    first, so ASCENDING SRT-REC gives AAAaaaaa then BBBbbbbb -- read out through
      *>    `RETURN ... INTO`, 14.9.34.4 GR5 b).
      *> The whole receiving area is displayed inside [ ] so a trailing-blank difference cannot be
      *> trimmed away by the corpus runner's per-line trailing-space normalisation.
      *> kb/Work PB348: every one of these five phrases used to build its implicit MOVE in the
      *> EMITTER, downstream of the bind-time MOVE screens and of the storage facts codegen consumes.
      *> The 2014 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB348P3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb348p3f.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRTF ASSIGN TO "pb348p3s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       SD SRTF.
       01 SRT-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-SEND PIC X(8) VALUE "BBBbbbbb".
       01 WS-SEND2 PIC X(8) VALUE "AAAaaaaa".
       01 WS-RW   PIC X(8) VALUE "RRRrrrrr".
       01 WS-RECV PIC X(8).
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           WRITE F-REC FROM WS-SEND
           MOVE WS-SEND2 TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "INTO1=[" WS-RECV "]"
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "INTO2=[" WS-RECV "]"
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE F-REC FROM WS-RW
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "RWFROM=[" WS-RECV "]"
           CLOSE F
           SORT SRTF ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           GOBACK.
       FEED.
           RELEASE SRT-REC FROM WS-SEND
           MOVE WS-SEND2 TO SRT-REC
           RELEASE SRT-REC.
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD INTO WS-RECV
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "RET=[" WS-RECV "]"
               END-RETURN
           END-PERFORM.
END PROGRAM PB348P3.
*>--- test
*> id: pb348-write-from-invalid-move-sender
*> rules: [SR-14.9.32.3-3, SR-14.9.51.3-6]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.51.3 syntax rule 6: "If record-name-1 is specified, identifier-1 or literal-1
*> shall be valid as a sending operand in a MOVE statement specifying record-name-1 as the receiving
*> operand."  The WRITE twin of the RELEASE case: a PIC 9(3) sender into a PIC A(8) record is
*> refused by 14.9.25.3 SR10 and Table 16 (COBOL0819), and 14.9.51.4 GR5 a) makes the FROM phrase
*> exactly that MOVE.
*> It is a SEPARATE fixture from its RELEASE sibling because the two verbs reached the same
*> inspection-free operand binder from different call sites, and the repo's most reproducible defect
*> shape is a dispatch with two arms of which only one is ever fixed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N6.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-OUT ASSIGN TO "pb348n6.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F-OUT.
01 F-REC PIC A(8).
WORKING-STORAGE SECTION.
01 WS-NUM PIC 9(3) VALUE 123.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F-OUT
    WRITE F-REC FROM WS-NUM
    CLOSE F-OUT
    STOP RUN.
*>--- test
*> id: pb348-release-from-zero-length-literal
*> rules: [SR-14.9.32.3-4]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.32.3 syntax rule 4: "Literal-1 shall not be a zero-length literal."  It is
*> RELEASE's rule ALONE: the FROM phrases of WRITE (14.9.51.3) and REWRITE (14.9.35.3) state no such
*> sentence, so kb/Work PB348 carries it on the RELEASE row of the per-verb rules table rather than
*> applying it to every FROM phrase.
*> 85 is not listed because the FROM phrase admits only identifier-1 at X3.23-1985, so a literal
*> sender there is refused by the edition gate COBOL0871 before SR4 is reached -- a different
*> rule, and a .err file names ONE diagnostic for every edition it lists.
*> This was a missing APPLICATION, not a missing capability: the compiler already owns the
*> zero-length-literal predicate and applies it in ControlFlowBinder, IntrinsicBinder,
*> DataBinder.Switches and CallBinder.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRTF ASSIGN TO "pb348n4s.tmp".
DATA DIVISION.
FILE SECTION.
SD SRTF.
01 SRT-REC PIC X(8).
WORKING-STORAGE SECTION.
01 EOF-FLAG PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN.
    SORT SRTF ON ASCENDING KEY SRT-REC
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN
    STOP RUN.
FEED.
    RELEASE SRT-REC FROM "".
DRAIN.
    PERFORM UNTIL EOF-FLAG = "Y"
        RETURN SRTF RECORD
            AT END MOVE "Y" TO EOF-FLAG
            NOT AT END DISPLAY "R=[" SRT-REC "]"
        END-RETURN
    END-PERFORM.
