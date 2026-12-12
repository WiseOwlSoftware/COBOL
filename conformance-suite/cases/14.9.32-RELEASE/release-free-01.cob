*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2650-release-from-literal-85
*> rules: [FMT-14.9.32.2]
*> portable: unverified
*>---
      *> kb/Work PB2650 -- RELEASE record-name-1 FROM literal-1 below the
      *> edition that introduced the literal operand. ISO 1989:2023
      *> 14.9.32.2 prints FROM { identifier-1 | literal-1 }; X3.23-1985
      *> prints FROM identifier-1 only, so at COBOL-85 the literal sender
      *> is refused by the FROM-phrase edition gate (construct
      *> from-literal-2002, COBOL0871), the one gate WRITE and REWRITE
      *> now share. The positive is 2002/pb2650_from_literal. The same
      *> program with FROM W-REC (an identifier) compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2650S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-F ASSIGN TO "pb2650s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S-F.
       01  S-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN.
           SORT S-F ON ASCENDING KEY S-REC
               INPUT PROCEDURE IS IP
               OUTPUT PROCEDURE IS OP.
           STOP RUN.
       IP.
           RELEASE S-REC FROM "HELLO".
       OP.
           RETURN S-F INTO W-REC AT END CONTINUE END-RETURN.
*>--- test
*> id: pb349-sort-flow-turn-at-85
*> rules: [GR-14.9.32.4-1, GR-14.9.34.4-1]
*> portable: unverified
*>---
      *> kb/Work PB349 -- the checked half of ISO 14.9.32.4 GR1 / 14.9.34.4 GR1 + GR3 below the
      *> edition that introduced the exception-checking model: the TURN directive (7.3.25) and
      *> the EC-FLOW-RELEASE / EC-FLOW-RETURN / EC-SORT-MERGE-RETURN names are COBOL-2002, so a
      *> COBOL-85 program cannot enable them; the refusal is the directive's own edition gate.
      >>TURN EC-FLOW-RELEASE EC-FLOW-RETURN EC-SORT-MERGE-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB349N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb349n85.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SRT-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ZZZ" TO SRT-REC.
           RELEASE SRT-REC.
           STOP RUN.
*>--- test
*> id: pb349_sort_merge_flow_ec
*> rules: [GR-14.9.32.4-1, GR-14.9.34.4-1, GR-14.9.34.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB349 -- the sort-merge FLOW exception conditions, CHECKED.
      *> ISO §2023:14.9.32.4 GR1: "A RELEASE statement may be executed only when it is
      *> within the range of an input procedure being executed by a SORT statement
      *> that references the file-name associated with record-name-1. If it is
      *> executed at any other time, the EC-FLOW-RELEASE exception condition is set
      *> to exist."
      *> §2023:14.9.34.4 GR1: "A RETURN statement may be executed only when it is within
      *> the range of an output procedure being executed by a MERGE or SORT
      *> statement that references file-name-1. If it is executed at any other
      *> time, the EC-FLOW-RETURN exception condition is set to exist."
      *> §2023:14.9.34.4 GR3: "After the execution of imperative-statement-1 in the AT
      *> END phrase, no RETURN statement may be executed as part of the current
      *> output procedure. If such a RETURN statement is executed, the
      *> EC-SORT-MERGE-RETURN exception condition is set to exist".
      *> All three are Table 13 Fatal; under >>TURN ... CHECKING ON the format-3
      *> declarative runs (§2023:14.6.13.1.3 GR5) and RESUME AT NEXT STATEMENT
      *> (§2023:14.9.33.4 GR2) continues after the offending statement, which is NOT
      *> executed: the raise precedes its action.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT, in execution order --
      *>   HANDLED=EC-FLOW-RELEASE   MAIN's RELEASE: no SORT is executing.
      *>   HANDLED=EC-FLOW-RETURN    MAIN's RETURN: no SORT/MERGE is executing; the
      *>                             RETURN is abandoned, so neither AT END nor
      *>                             NOT AT END runs (no "MAIN-AT-END" line).
      *>   R=AAA / R=BBB             OUT-P returns the two records IN-P released,
      *>                             ascending on SR-KEY (§2023:14.9.40.4 GR8a;
      *>                             the stranded ZZZ is not among them.
      *>   AT-END                    the third RETURN finds no next record (GR3).
      *>   HANDLED=EC-SORT-MERGE-RETURN   the fourth RETURN, after AT END ran.
      *>   AFTER-SORT N=2            two records were made available.
      *> Negative control: no condition is raised for the RELEASEs inside IN-P or the
      *> first three RETURNs inside OUT-P, although all three names are enabled.
      >>TURN EC-FLOW-RELEASE EC-FLOW-RETURN EC-SORT-MERGE-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB349FLOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb349-flow.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SRT-REC.
          05 SR-KEY  PIC X(3).
          05 SR-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 0.
       01 WS-EOF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RELEASE
               EC-FLOW-RETURN EC-SORT-MERGE-RETURN.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "ZZZ" TO SR-KEY.
           MOVE "zzzzz" TO SR-DATA.
           RELEASE SRT-REC.
           RETURN SF
               AT END DISPLAY "MAIN-AT-END"
               NOT AT END DISPLAY "MAIN-NOT-AT-END"
           END-RETURN.
           SORT SF ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IN-P
               OUTPUT PROCEDURE OUT-P.
           DISPLAY "AFTER-SORT N=" WS-N.
           GOBACK.
       IN-P.
           MOVE "BBB" TO SR-KEY.
           MOVE "bbbbb" TO SR-DATA.
           RELEASE SRT-REC.
           MOVE "AAA" TO SR-KEY.
           MOVE "aaaaa" TO SR-DATA.
           RELEASE SRT-REC.
       OUT-P.
           PERFORM UNTIL WS-EOF = 1
               RETURN SF
                   AT END
                       MOVE 1 TO WS-EOF
                       DISPLAY "AT-END"
                   NOT AT END
                       ADD 1 TO WS-N
                       DISPLAY "R=" SR-KEY
               END-RETURN
           END-PERFORM.
           RETURN SF
               AT END DISPLAY "SECOND-AT-END"
           END-RETURN.
END PROGRAM PB349FLOW.
*>--- test
*> id: pb1195_released_record_also_available_out_of_line
*> rules: [GR-14.9.32.4-3, GR-14.9.35.4-6, GR-14.9.51.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.51.4 GR4 (WRITE), §2023:14.9.35.4 GR6 (REWRITE), §2023:14.9.32.4 GR3 (RELEASE) - SAME RECORD AREA.
      *> The three statements say nearly the same thing: the logical record released "is no longer available in the record area unless"
      *> the file is "specified in a SAME RECORD AREA clause. The logical record is also available as a record of
      *> other file-names referenced in the same SAME RECORD AREA clause ..., as well as the file associated with
      *> record-name-1." §2023:12.4.6.4.4 GR2 makes the listed files share one area "for processing the current logical
      *> record", and §2023:12.4.6.4.4 GR2 says the same of a record READ.
      *> A DYNAMIC LENGTH elementary record (§2023:13.18.19, §2023:8.5.1.10) is OUT OF LINE (docs/CONFORMANCE.md D-FRA): it has no
      *> character window over the shared area, so the one-area rule has to be carried out by a store at each
      *> statement. A READ already made the record available in it; WRITE, REWRITE and RELEASE did not.
      *>
      *> WHY EACH LEG CAN FAIL (every expected value is the rule's own text; the contents of the area BEYOND the
      *> released record are not defined by these rules, so the program displays only the released bytes):
      *>   W1  - WRITE of the out-of-line record F1-DYN: the record is also available as F2-REC, a record of F2.
      *>   W2  - WRITE of the character record F2-REC: also available as F1-DYN, a record of F1, at the record's
      *>         own length (8).
      *>   R   - READ of F1, whose every record is out of line: made available in F2-REC, a record of the clause.
      *>   RW  - REWRITE of F1-DYN: also available as F2-REC.
      *>   RW2 - REWRITE of F2-REC: also available as F1-DYN.
      *>   REL - RELEASE of the sort file's record SRT-REC: also available as F3-DYN, the out-of-line record of F3,
      *>         which is in the same clause as the sort file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1195AA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1195a.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb1195b.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT SRT ASSIGN TO "pb1195s.dat".
           SELECT F3 ASSIGN TO "pb1195c.dat" ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME RECORD AREA FOR SRT F3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-DYN PIC X DYNAMIC LENGTH.
       FD  F2.
       01  F2-REC PIC X(8).
       SD  SRT.
       01  SRT-REC PIC X(4).
       FD  F3.
       01  F3-DYN PIC X DYNAMIC LENGTH.
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN SECTION.
       M-1.
      *> W1 - WRITE F1-DYN.
           OPEN OUTPUT F1.
           MOVE "HELLO" TO F1-DYN.
           WRITE F1-DYN.
           DISPLAY "W1 " F2-REC (1:5).
           MOVE "AAAAA" TO F1-DYN.
           WRITE F1-DYN.
           CLOSE F1.
      *> W2 - WRITE F2-REC.
           OPEN OUTPUT F2.
           MOVE "WORLD123" TO F2-REC.
           WRITE F2-REC.
           MOVE FUNCTION LENGTH(F1-DYN) TO WS-LEN.
           DISPLAY "W2 [" F1-DYN "] " WS-LEN.
           CLOSE F2.
      *> R and RW - F1 open I-O: READ, then REWRITE the second record.
           OPEN I-O F1.
           READ F1.
           DISPLAY "R F1=[" F1-DYN "] F2=" F2-REC (1:5).
           READ F1.
           MOVE "BBBBB" TO F1-DYN.
           REWRITE F1-DYN.
           DISPLAY "RW F2=" F2-REC (1:5).
      *> RW2 - F2 open I-O beside it: READ then REWRITE F2-REC.
           OPEN I-O F2.
           READ F2.
           MOVE "NEWVALUE" TO F2-REC.
           REWRITE F2-REC.
           DISPLAY "RW2 [" F1-DYN "]".
           CLOSE F2.
           CLOSE F1.
      *> REL - RELEASE under a SAME RECORD AREA clause naming the sort file and F3.
           OPEN OUTPUT F3.
           SORT SRT ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           CLOSE F3.
           DISPLAY "DONE".
           GOBACK.
       FEED SECTION.
       FEED-1.
           MOVE "KEY1" TO SRT-REC.
           RELEASE SRT-REC.
           DISPLAY "REL [" F3-DYN "]".
       DRAIN SECTION.
       DRAIN-1.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRT RECORD
                   AT END MOVE "Y" TO WS-EOF
               END-RETURN
           END-PERFORM.
END PROGRAM PB1195AA.
*>--- test
*> id: pb348-release-from-quote-numeric-removed-2023
*> rules: [GR-14.9.32.4-4]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.32.4 general rule 4 a): RELEASE record-name-1 FROM literal-1 is "MOVE literal-1
*> TO record-name-1 according to the rules specified for the MOVE statement".  The rules specified
*> for the MOVE statement include the 14.9.25.3 SR5 restriction on an alphanumeric figurative sender
*> to a numeric receiver, which Annex F.2 records as REMOVED at COBOL-2023 -- so the implicit move
*> is removed exactly as the explicit one is, and the program is refused (COBOL0902).
*> The EDITION half of kb/Work PB348.  At 2023 the explicit `MOVE QUOTE TO SRT-NUM` errored while
*> `RELEASE SRT-NUM FROM QUOTE` compiled with NO DIAGNOSTIC AT ALL: "according to the rules
*> specified for the MOVE statement" was applied at no edition, because the implicit move was
*> constructed after binding and no version-conformance pass could see it.  Its positive twin is
*> conformance:cases/14.9.32-RELEASE/pb348_release_from_figurative_image_2002, where the same statement is valid and runs.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N9.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRTF ASSIGN TO "pb348n9s.tmp".
DATA DIVISION.
FILE SECTION.
SD SRTF.
01 SRT-NUM PIC 9(3).
WORKING-STORAGE SECTION.
01 EOF-FLAG PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN.
    SORT SRTF ON ASCENDING KEY SRT-NUM
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN
    STOP RUN.
FEED.
    RELEASE SRT-NUM FROM QUOTE.
DRAIN.
    PERFORM UNTIL EOF-FLAG = "Y"
        RETURN SRTF RECORD
            AT END MOVE "Y" TO EOF-FLAG
            NOT AT END DISPLAY "R=[" SRT-NUM "]"
        END-RETURN
    END-PERFORM.
*>--- test
*> id: pb348_release_from_figurative_image_2002
*> rules: [GR-14.9.32.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.32.4 GR4 a): `RELEASE record-name-1 FROM literal-1` is "MOVE literal-1 TO
      *> record-name-1 according to the rules specified for the MOVE statement", followed by the same
      *> RELEASE without the FROM phrase.  This program writes that statement beside the explicit pair
      *> and displays the record area after each, so "equivalent" is what is measured.
      *> DERIVATION.  14.9.25.3 SR5 permits an alphanumeric figurative constant to move to a numeric
      *> receiver at this edition, and Table 16 makes it an alphanumeric-to-alphanumeric move of the
      *> quotation-mark character into the receiver's three character positions, so both the FROM form
      *> and the explicit MOVE leave SRT-NUM holding three quotation marks; 14.9.40.4 GR8 a) then
      *> returns the two equal-keyed records unchanged.  Every displayed line is three quotation marks
      *> inside [ ].
      *> WHY THIS EXACT PROGRAM (kb/Work PB348).  `MOVE QUOTE TO SRT-NUM` + `RELEASE SRT-NUM` ran; the
      *> equivalent `RELEASE SRT-NUM FROM QUOTE` ABORTED THE RUN with an unhandled
      *> NotImplementedCobolFeatureException before the record was released, so the sort never
      *> completed.  The cause was not a missing rule but a missing FACT: MoveBinder marks the numeric
      *> DISPLAY receiver image-forced, StorageFormPass consumes that mark, and the implicit move was
      *> being constructed in the EMITTER -- downstream of both.  Its 2023 twin, where the same
      *> statement is REMOVED, is conformance:cases/14.9.32-RELEASE/pb348-release-from-quote-numeric-removed-2023.
      *> The 2002 leg: SR5's sender is VALID here, with no diagnostic at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB348Q2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb348q2s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SRTF.
       01 SRT-NUM PIC 9(3).
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           SORT SRTF ON ASCENDING KEY SRT-NUM
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           GOBACK.
       FEED.
           RELEASE SRT-NUM FROM QUOTE
           DISPLAY "AFTER-FROM=[" SRT-NUM "]"
           MOVE QUOTE TO SRT-NUM
           RELEASE SRT-NUM
           DISPLAY "AFTER-MOVE=[" SRT-NUM "]".
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "SORTED=[" SRT-NUM "]"
               END-RETURN
           END-PERFORM.
END PROGRAM PB348Q2.
*>--- test
*> id: pb348_release_from_figurative_image_2014
*> rules: [GR-14.9.32.4-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.32.4 GR4 a): `RELEASE record-name-1 FROM literal-1` is "MOVE literal-1 TO
      *> record-name-1 according to the rules specified for the MOVE statement", followed by the same
      *> RELEASE without the FROM phrase.  This program writes that statement beside the explicit pair
      *> and displays the record area after each, so "equivalent" is what is measured.
      *> DERIVATION.  14.9.25.3 SR5 permits an alphanumeric figurative constant to move to a numeric
      *> receiver at this edition, and Table 16 makes it an alphanumeric-to-alphanumeric move of the
      *> quotation-mark character into the receiver's three character positions, so both the FROM form
      *> and the explicit MOVE leave SRT-NUM holding three quotation marks; 14.9.40.4 GR8 a) then
      *> returns the two equal-keyed records unchanged.  Every displayed line is three quotation marks
      *> inside [ ].
      *> WHY THIS EXACT PROGRAM (kb/Work PB348).  `MOVE QUOTE TO SRT-NUM` + `RELEASE SRT-NUM` ran; the
      *> equivalent `RELEASE SRT-NUM FROM QUOTE` ABORTED THE RUN with an unhandled
      *> NotImplementedCobolFeatureException before the record was released, so the sort never
      *> completed.  The cause was not a missing rule but a missing FACT: MoveBinder marks the numeric
      *> DISPLAY receiver image-forced, StorageFormPass consumes that mark, and the implicit move was
      *> being constructed in the EMITTER -- downstream of both.  Its 2023 twin, where the same
      *> statement is REMOVED, is conformance:cases/14.9.32-RELEASE/pb348-release-from-quote-numeric-removed-2023.
      *> The 2014 leg: Annex E.2 item 21 makes the sender OBSOLETE, so the compiler warns
      *> COBOL0903 and the semantics are unchanged -- and it now warns on the IMPLICIT move
      *> as well as on the explicit one, which is the edition half of the same defect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB348Q3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb348q3s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SRTF.
       01 SRT-NUM PIC 9(3).
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           SORT SRTF ON ASCENDING KEY SRT-NUM
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           GOBACK.
       FEED.
           RELEASE SRT-NUM FROM QUOTE
           DISPLAY "AFTER-FROM=[" SRT-NUM "]"
           MOVE QUOTE TO SRT-NUM
           RELEASE SRT-NUM
           DISPLAY "AFTER-MOVE=[" SRT-NUM "]".
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "SORTED=[" SRT-NUM "]"
               END-RETURN
           END-PERFORM.
END PROGRAM PB348Q3.
*>--- test
*> id: pb236-release-record-not-sd
*> rules: [SR-14.9.32.3-1]
*> portable: unverified
*>---
*> kb/Work PB236 - ISO 14.9.32.3 SR1: "Record-name-1 shall be the name of a logical record in a sort-merge
*> file description entry and it may be qualified." F-REC is a record of an FD.
*> THE RELEASE IS BEHIND A GO TO ON PURPOSE. That is the shape the defect was measured on: with the statement
*> on a path the flow skips, the run-time loud never fired either, so this program COMPILED AND RAN TO NORMAL
*> COMPLETION with no message at any stage - illegal source shipped in silence. ISO 4.2.2 paragraph 2 makes
*> the compile-time mechanism mandatory for "the general formats and the explicit syntax rules", and a
*> compile-time verdict does not care whether the statement is reached.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB236RELNOSD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-OUT ASSIGN TO "pb236relnosd.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F-OUT.
01 F-REC PIC X(20).
WORKING-STORAGE SECTION.
01 WS-REC PIC X(20) VALUE "HELLO".
PROCEDURE DIVISION.
MAIN.
    GO TO SKIPPER.
    RELEASE F-REC FROM WS-REC.
SKIPPER.
    STOP RUN.
*>--- test
*> id: pb347-release-subordinate-item
*> rules: [SR-14.9.32.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.32.3 syntax rule 1: "Record-name-1 shall be the name of a logical record
*> in a sort-merge file description entry and it may be qualified."
*> A 05 item subordinate to a record is not itself a logical record, so it is not a record-name-1.
*> Accepted, the compiler released SR-DATA's 5-byte image space-extended to the SD's 8 bytes: a record
*> the program never released, injected into the sorted result.
*> §2023:4.2.2 makes the compile-time indication mandatory for "violations of the general formats and the
*> explicit syntax rules of standard COBOL". The rule is written identically in 1985, 2002 and 2014, so
*> there is no edition gate and every edition rejects. COBOL1757 (kb/Work PB347).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb347n1.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SRTF.
       01  SRT-REC.
           05  SR-KEY   PIC X(3).
           05  SR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRTF ASCENDING KEY SR-KEY
                INPUT PROCEDURE IS IN-PROC
                OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       IN-PROC.
           MOVE "AAA" TO SR-KEY.
           MOVE "aaaaa" TO SR-DATA.
           RELEASE SR-DATA.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "R=[" SRT-REC "]"
               END-RETURN
           END-PERFORM.
*>--- test
*> id: pb6488-s2-release-not-sd-2002
*> rules: [SR-14.9.32.3-1]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb236-release-record-not-sd, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> kb/Work PB236 - ISO 14.9.32.3 SR1: "Record-name-1 shall be the name of a logical record in a sort-merge
*> file description entry and it may be qualified." F-REC is a record of an FD.
*> THE RELEASE IS BEHIND A GO TO ON PURPOSE. That is the shape the defect was measured on: with the statement
*> on a path the flow skips, the run-time loud never fired either, so this program COMPILED AND RAN TO NORMAL
*> COMPLETION with no message at any stage - illegal source shipped in silence. ISO 4.2.2 paragraph 2 makes
*> the compile-time mechanism mandatory for "the general formats and the explicit syntax rules", and a
*> compile-time verdict does not care whether the statement is reached.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S2RELEASENOTSD2002.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-OUT ASSIGN TO "pb236relnosd.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F-OUT.
01 F-REC PIC X(20).
WORKING-STORAGE SECTION.
01 WS-REC PIC X(20) VALUE "HELLO".
PROCEDURE DIVISION.
MAIN.
    GO TO SKIPPER.
    RELEASE F-REC FROM WS-REC.
SKIPPER.
    STOP RUN.
*>--- test
*> id: pb347-release-refmod-record
*> rules: [SR-14.9.32.3-1, FMT-14.9.32.2]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.32.3 syntax rule 1: "Record-name-1 shall be the name of a logical record
*> in a sort-merge file description entry and it may be qualified."
*> A record-name is a user-defined word (§2023:8.3.2.2.25) and §2023:5.2.4 gives that operand type "User-defined
*> word, including qualification and subscripting if needed" - those two decorations and no other.
*> §2023:8.4.3.3.3 SR5 permits reference modification only "anywhere an identifier referencing a data item
*> of class alphanumeric, boolean, or national is permitted", and its NOTE draws the consequence:
*> "where data-name-n is used in a general format or syntax rule, then reference-modification is not
*> permitted". The printed general format writes record-name-1, not identifier-1.
*> Accepted, RELEASE SRT-REC(1:3) put a 3-byte record into an 8-byte sort file.
*> §2023:4.2.2 makes the compile-time indication mandatory for "violations of the general formats and the
*> explicit syntax rules of standard COBOL". The rule is written identically in 1985, 2002 and 2014, so
*> there is no edition gate and every edition rejects. COBOL1757 (kb/Work PB347).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb347n2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SRTF.
       01  SRT-REC.
           05  SR-KEY   PIC X(3).
           05  SR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRTF ASCENDING KEY SR-KEY
                INPUT PROCEDURE IS IN-PROC
                OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       IN-PROC.
           MOVE "AAA" TO SR-KEY.
           MOVE "aaaaa" TO SR-DATA.
           RELEASE SRT-REC(1:3).
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "R=[" SRT-REC "]"
               END-RETURN
           END-PERFORM.
*>--- test
*> id: pb6488-s2-record-refmod-2002
*> rules: [SR-14.9.32.3-1, FMT-14.9.32.2]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb347-release-refmod-record, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> ISO 1989:2023 §2023:14.9.32.3 syntax rule 1: "Record-name-1 shall be the name of a logical record
*> in a sort-merge file description entry and it may be qualified."
*> A record-name is a user-defined word (§2023:8.3.2.2.25) and §2023:5.2.4 gives that operand type "User-defined
*> word, including qualification and subscripting if needed" - those two decorations and no other.
*> §2023:8.4.3.3.3 SR5 permits reference modification only "anywhere an identifier referencing a data item
*> of class alphanumeric, boolean, or national is permitted", and its NOTE draws the consequence:
*> "where data-name-n is used in a general format or syntax rule, then reference-modification is not
*> permitted". The printed general format writes record-name-1, not identifier-1.
*> Accepted, RELEASE SRT-REC(1:3) put a 3-byte record into an 8-byte sort file.
*> §2023:4.2.2 makes the compile-time indication mandatory for "violations of the general formats and the
*> explicit syntax rules of standard COBOL". The rule is written identically in 1985, 2002 and 2014, so
*> there is no edition gate and every edition rejects. COBOL1757 (kb/Work PB347).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2RECORDREFMOD2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb347n2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SRTF.
       01  SRT-REC.
           05  SR-KEY   PIC X(3).
           05  SR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRTF ASCENDING KEY SR-KEY
                INPUT PROCEDURE IS IN-PROC
                OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       IN-PROC.
           MOVE "AAA" TO SR-KEY.
           MOVE "aaaaa" TO SR-DATA.
           RELEASE SRT-REC(1:3).
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "R=[" SRT-REC "]"
               END-RETURN
           END-PERFORM.
