*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb350-return-reversed-not-only
*> rules: [FMT-14.9.34.2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.34.2 with §2023:14.9.34.3 SR4 — the REVERSED-ORDER arm, written with only its NOT AT END half.
      *> SR4 says "The AT END phrase and the NOT AT END phrase, when specified, may be written in reversed
      *> order": it permits REVERSING the two phrases, and "when specified" is a condition on the reversal,
      *> not a licence to omit either one. The AT END line of the general format is still unbracketed, so it
      *> is still mandatory (§2023:5.2.6.2), and this program is rejected at every edition.
      *> ⛔ THIS IS THE SECOND GRAMMAR ARM, and the reason the screen lives in the binder rather than in
      *> returnAtEndPhrase: `NOT AT? END statementBlock (AT? END statementBlock)?` made the AT END HALF of the
      *> reversed pair optional too, so a screen that only asked whether the PHRASE NODE was present would
      *> have left this arm compiling (CLAUDE.md rule 4 — the two-arm dispatch with one arm fixed). The bind
      *> screen asks instead whether the AT END BLOCK is null once PhraseBlocks.Bind has bound each phrase
      *> by its role (the shared conditionalPhrases rule, kb/Work PB3830), one test covering every spelling.
      *> The legal complement — the SAME reversal with BOTH halves — is exercised by DRAIN-2 of
      *> conformance-suite/cases/14.9.34-RETURN/pb350_return_at_end_required.cob and must keep compiling.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB350N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb350n2-wk".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 S-REC.
          05 S-K PIC 9.
          05 S-T PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-1.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS FEED-1
               OUTPUT PROCEDURE IS DRAIN-1.
           STOP RUN.
       FEED-1.
           MOVE 2 TO S-K MOVE "BBB" TO S-T RELEASE S-REC.
           MOVE 1 TO S-K MOVE "AAA" TO S-T RELEASE S-REC.
       DRAIN-1.
           RETURN SF NOT AT END DISPLAY "R=" S-T END-RETURN.
           ADD 1 TO WS-N.
           IF WS-N < 4 GO TO DRAIN-1.
*>--- test
*> id: pb350-return-without-at-end
*> rules: [FMT-14.9.34.2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.34.2 — the AT END phrase OMITTED ENTIRELY. The general format prints
      *>     AT END imperative-statement-1
      *> on its own line with NO brackets, between the bracketed [ NOT AT END … ] and [ END-RETURN ]; per
      *> §2023:5.2.6.2 brackets are the only convention that makes a portion of a general format omissible and per
      *> §2023:5.2.2 an underlined keyword is required subject to those conventions, so the phrase is MANDATORY.
      *> Nothing in the rule is edition-dependent — it is a property of the printed format, not of a feature
      *> introduction — hence all four reject-at years.
      *> Until kb/Work PB350 this compiled clean at every edition and produced a WRONG ANSWER: §2023:14.9.34.4 GR3
      *> makes imperative-statement-1 the only defined destination for control at end of data, so with no AT
      *> END phrase control fell THROUGH the statement onto a record area the same rule leaves undefined, and
      *> a loop written on RETURN could never terminate from the statement — this program printed the
      *> previous record again instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB350N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb350n1-wk".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 S-REC.
          05 S-K PIC 9.
          05 S-T PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-1.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS FEED-1
               OUTPUT PROCEDURE IS DRAIN-1.
           STOP RUN.
       FEED-1.
           MOVE 2 TO S-K MOVE "BBB" TO S-T RELEASE S-REC.
           MOVE 1 TO S-K MOVE "AAA" TO S-T RELEASE S-REC.
       DRAIN-1.
           RETURN SF RECORD END-RETURN.
           DISPLAY "R=" S-T.
           ADD 1 TO WS-N.
           IF WS-N < 4 GO TO DRAIN-1.
*>--- test
*> id: pb350_return_at_end_required
*> rules: [FMT-14.9.34.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.34.2 — RETURN's AT END phrase is MANDATORY, and the two shapes that keep it so are legal.
      *> The general format (rendered from the printed page, folio 708) writes
      *>     RETURN file-name-1 RECORD [ INTO identifier-1 ]
      *>         AT END imperative-statement-1
      *>         [ NOT AT END imperative-statement-2 ]
      *>         [ END-RETURN ]
      *> — the AT END line carries NO brackets while the two lines under it do, and §2023:5.2.6.2 makes brackets
      *> the only convention that lets a portion of a general format be omitted. This is the ACCEPT side of
      *> COBOL1850 (kb/Work PB350): both a bare AT END and the §2023:14.9.34.3 SR4 REVERSED pair still compile,
      *> because the screen keys on the AT END phrase being ABSENT, never on the order it is written in.
      *>
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · §2023:14.9.40.4 GR8a: "If the contents of the corresponding key data items are not equal and the key
      *>    is associated with the ASCENDING phrase, the record containing the key data item with the lower
      *>    value is returned first" — released 3/CCC, 1/AAA, 2/BBB, so every drain returns AAA, BBB, CCC.
      *>  · §2023:14.9.34.4 GR4: with no at end condition "control is transferred to imperative-statement-2, if
      *>    specified; otherwise, control is transferred to the end of the RETURN statement". DRAIN-1 writes
      *>    NO NOT AT END phrase, so its three successful returns fall to the end of the statement and the
      *>    guarded DISPLAY after END-RETURN prints A=AAA / A=BBB / A=CCC. DRAIN-2 writes one, in SR4's
      *>    reversed order, so its three successful returns transfer INTO it and print B=AAA / B=BBB / B=CCC.
      *>  · §2023:14.9.34.4 GR3: on the fourth execution "the at end condition is set to exist and control is
      *>    transferred to imperative-statement-1 of the AT END phrase. If control is returned from
      *>    imperative-statement-1, control is then transferred to the end of the RETURN statement" — so each
      *>    AT END sets its flag, the PERFORM UNTIL re-tests it and the loop ends. The same rule says the
      *>    record area is UNDEFINED once the at end condition exists, which is why DRAIN-1's DISPLAY is
      *>    guarded by the flag and DRAIN-2 reads the record only from the NOT AT END arm.
      *>  · Six R-lines then DONE, in that order, because the two SORT statements execute in written order
      *>    (§2023:14.9.40.4 GR4 — the output procedure runs to its end before the SORT statement completes).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB350AE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO "pb350ae-w1".
           SELECT SF2 ASSIGN TO "pb350ae-w2".
       DATA DIVISION.
       FILE SECTION.
       SD SF1.
       01 S1-REC.
          05 S1-K PIC 9.
          05 S1-T PIC X(3).
       SD SF2.
       01 S2-REC.
          05 S2-K PIC 9.
          05 S2-T PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF1 PIC X VALUE "N".
       01 WS-EOF2 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-1.
           SORT SF1 ON ASCENDING KEY S1-K
               INPUT PROCEDURE IS FEED-1
               OUTPUT PROCEDURE IS DRAIN-1.
           SORT SF2 ON ASCENDING KEY S2-K
               INPUT PROCEDURE IS FEED-2
               OUTPUT PROCEDURE IS DRAIN-2.
           DISPLAY "DONE".
           GOBACK.
       FEED-1.
           MOVE 3 TO S1-K MOVE "CCC" TO S1-T RELEASE S1-REC.
           MOVE 1 TO S1-K MOVE "AAA" TO S1-T RELEASE S1-REC.
           MOVE 2 TO S1-K MOVE "BBB" TO S1-T RELEASE S1-REC.
       DRAIN-1.
      *> The MINIMAL legal form: AT END alone, no NOT AT END, no reversal.
           PERFORM UNTIL WS-EOF1 = "Y"
               RETURN SF1 RECORD
                   AT END MOVE "Y" TO WS-EOF1
               END-RETURN
               IF WS-EOF1 = "N"
                   DISPLAY "A=" S1-T
               END-IF
           END-PERFORM.
       FEED-2.
           MOVE 3 TO S2-K MOVE "CCC" TO S2-T RELEASE S2-REC.
           MOVE 1 TO S2-K MOVE "AAA" TO S2-T RELEASE S2-REC.
           MOVE 2 TO S2-K MOVE "BBB" TO S2-T RELEASE S2-REC.
       DRAIN-2.
      *> §2023:14.9.34.3 SR4 — the AT END and NOT AT END phrases written in REVERSED order. The AT END phrase is
      *> present, so COBOL1850 must NOT fire: the screen reads the phrase's PRESENCE, not its position.
           PERFORM UNTIL WS-EOF2 = "Y"
               RETURN SF2 RECORD
                   NOT AT END DISPLAY "B=" S2-T
                   AT END MOVE "Y" TO WS-EOF2
               END-RETURN
           END-PERFORM.
END PROGRAM PB350AE.
*>--- test
*> id: pb351-return-at-end-conditional
*> rules: [FMT-14.9.34.2]
*> portable: unverified
*>---
      *> kb/Work PB351 (row FMT-14.9.34.2). ISO 14.9.34.2 writes imperative-statement-1 after AT END, and
      *> 14.5.1: "Any statement with a conditional phrase that is not terminated by its explicit scope
      *> terminator is a conditional statement" - so the IF with no END-IF below is a conditional statement
      *> where only an imperative statement is admitted, although NOT AT END ends it for the parser. Refused
      *> COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB351NR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB351NR.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 S-REC.
          05 S-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "ONE" TO S-KEY.
           RELEASE S-REC.
       DRAIN SECTION.
       DRAIN-P.
           RETURN SF
               AT END IF WS-EOF = "N" MOVE "Y" TO WS-EOF
               NOT AT END DISPLAY "R=" S-KEY
           END-RETURN.
*>--- test
*> id: pb6488-s2-return-no-at-end-2002
*> rules: [FMT-14.9.34.2]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb350-return-without-at-end, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> ISO §2023:14.9.34.2 — the AT END phrase OMITTED ENTIRELY. The general format prints
      *>     AT END imperative-statement-1
      *> on its own line with NO brackets, between the bracketed [ NOT AT END … ] and [ END-RETURN ]; per
      *> §2023:5.2.6.2 brackets are the only convention that makes a portion of a general format omissible and per
      *> §2023:5.2.2 an underlined keyword is required subject to those conventions, so the phrase is MANDATORY.
      *> Nothing in the rule is edition-dependent — it is a property of the printed format, not of a feature
      *> introduction — hence all four reject-at years.
      *> Until kb/Work PB350 this compiled clean at every edition and produced a WRONG ANSWER: §2023:14.9.34.4 GR3
      *> makes imperative-statement-1 the only defined destination for control at end of data, so with no AT
      *> END phrase control fell THROUGH the statement onto a record area the same rule leaves undefined, and
      *> a loop written on RETURN could never terminate from the statement — this program printed the
      *> previous record again instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2RETURNNOATEND2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb350n1-wk".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 S-REC.
          05 S-K PIC 9.
          05 S-T PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-1.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS FEED-1
               OUTPUT PROCEDURE IS DRAIN-1.
           STOP RUN.
       FEED-1.
           MOVE 2 TO S-K MOVE "BBB" TO S-T RELEASE S-REC.
           MOVE 1 TO S-K MOVE "AAA" TO S-T RELEASE S-REC.
       DRAIN-1.
           RETURN SF RECORD END-RETURN.
           DISPLAY "R=" S-T.
           ADD 1 TO WS-N.
           IF WS-N < 4 GO TO DRAIN-1.
*>--- test
*> id: pb337-return-into-not-admissible
*> rules: [SR-14.9.34.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.34.3 syntax rule 2: "The INTO phrase may be specified in a RETURN statement:
*> a) If only one record description is subordinate to the sort-merge file description entry, or
*> b) If all record-names associated with file-name-1 and the data item referenced by identifier-1
*> describe an alphanumeric group item or an elementary item of category alphanumeric or category
*> national."
*> The RETURN twin of pb337-read-into-not-admissible, and the SD wording differs from the FD's:
*> READ's arm a) also admits "no record description entry" because 13.4.5.3 SR3 permits a
*> record-less FD, while 13.4.6.3 SR2 requires a record description under an SD.  Here the SD has
*> TWO -- an alphanumeric group and an elementary category-NUMERIC item -- so arm a) fails and
*> S-NUM fails arm b).  COBOL1994.
*> Before kb/Work PB337 this compiled and ran, printing INTO=1ONE / INTO=2TWO.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB337N2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "pb337n2s.tmp".
DATA DIVISION.
FILE SECTION.
SD SF.
01 S-REC.
   05 S-K PIC X(6).
01 S-NUM PIC 9(6).
WORKING-STORAGE SECTION.
01 WS-RECV PIC X(6).
PROCEDURE DIVISION.
MAIN.
    SORT SF ASCENDING S-K
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN
    STOP RUN.
FEED.
    MOVE "1ONE  " TO S-REC
    RELEASE S-REC
    MOVE "2TWO  " TO S-REC
    RELEASE S-REC.
DRAIN.
    RETURN SF INTO WS-RECV
        AT END CONTINUE
    END-RETURN
    DISPLAY "INTO=" WS-RECV.
*>--- test
*> id: pb337-return-into-strong-record-areas
*> rules: [SR-14.9.34.3-3]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.34.3 syntax rule 3: "If identifier-1 is a strongly-typed group item, there
*> shall be exactly one record area subordinate to the SD for file-name-1.  This record area shall
*> be a strongly-typed group item of the same type as identifier-1."
*> The RETURN twin of pb337-read-into-strong-record-areas, and the wording differs: READ's rule 2
*> says "at most one ... if specified" because 13.4.5.3 SR3 permits an FD with no record
*> description entry, while this one says "exactly one" -- 13.4.6.3 SR2 requires a record
*> description under an SD.  The SD here has TWO record areas.  COBOL1995.
*> 85 is not listed: TYPEDEF and the STRONG phrase are 2002 introductions.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB337N4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "pb337n4s.tmp".
DATA DIVISION.
FILE SECTION.
SD SF.
01 S-REC.
   05 S-K PIC X(6).
01 PLAIN.
   05 P-K PIC X(6).
WORKING-STORAGE SECTION.
01 TA IS TYPEDEF STRONG.
   05 TA-K PIC X(6).
01 WS-RECV TYPE TA.
PROCEDURE DIVISION.
MAIN.
    SORT SF ASCENDING S-K
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN
    STOP RUN.
FEED.
    MOVE "1ONE  " TO S-REC
    RELEASE S-REC.
DRAIN.
    RETURN SF INTO WS-RECV
        AT END CONTINUE
    END-RETURN
    DISPLAY "INTO=" TA-K OF WS-RECV.
*>--- test
*> id: pb348-return-into-strong-group
*> rules: [SR-14.9.34.3-3, GR-14.9.34.4-5]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.34.4 general rule 5 b): "The current record is moved from the record area to
*> the area specified by identifier-1 according to the rules for the MOVE statement without the
*> CORRESPONDING phrase."  Those rules include 14.9.25.3 syntax rule 2, which with 8.5.3.3 requires
*> the sending operand of a MOVE whose receiver is a strongly-typed group to be a group item of the
*> SAME type.  The SD record area here is an ordinary group, so the move is invalid and the RETURN
*> is refused (COBOL1533).
*> Before kb/Work PB348 this program compiled and ran silently while the identical MOVE written out
*> explicitly was rejected -- the INTO move was built in the emitter and no bind pass ever saw it.
*> 85 is not listed: TYPEDEF and the STRONG phrase are 2002 introductions, so the 1985 leg is
*> refused by the edition gate rather than by GR5 b).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N7.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRTF ASSIGN TO "pb348n7s.tmp".
DATA DIVISION.
FILE SECTION.
SD SRTF.
01 SRT-REC.
   05 SRT-A PIC X(4).
WORKING-STORAGE SECTION.
01 TA IS TYPEDEF STRONG.
   05 TA-A PIC X(4).
01 WS-RECV TYPE TA.
01 EOF-FLAG PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN.
    SORT SRTF ON ASCENDING KEY SRT-A
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN
    STOP RUN.
FEED.
    MOVE "ABCD" TO SRT-A
    RELEASE SRT-REC.
DRAIN.
    PERFORM UNTIL EOF-FLAG = "Y"
        RETURN SRTF RECORD INTO WS-RECV
            AT END MOVE "Y" TO EOF-FLAG
            NOT AT END DISPLAY "R=[" WS-RECV "]"
        END-RETURN
    END-PERFORM.
