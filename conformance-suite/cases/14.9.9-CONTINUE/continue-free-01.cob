*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_implicit_continue_zero
*> rules: [GR-14.9.9.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.9.4 2 — "Implicit CONTINUE statements shall be processed as if AFTER ZERO SECONDS were
      *> specified."  WHAT THAT MEANS, derived from §2023:14.9.9.4 1 with arithmetic-expression-1 = 0:
      *>   (a) 0 is NOT less than zero, so GR1's a)/b)/c) arm cannot be entered — an implicit CONTINUE may
      *>       never set EC-CONTINUE-LESS-THAN-ZERO;
      *>   (b) GR1's tail applies instead — "execution is suspended for the period of time determined by
      *>       arithmetic-expression-1.  When the time is passed, execution continues with the next executable
      *>       statement" — so control must ARRIVE at the next executable statement of each implicit site.
      *> ⚠ HONEST SCOPE: the DURATION itself is not assertable — a wall-clock assertion is a flake, and an
      *> implicit CONTINUE is a conceptual device that is never written in source, so no program can time one.
      *> (a) and (b) are the whole of the rule's OBSERVABLE content and are what this golden pins.
      *> THE EVIDENCE IS ARMED FIRST.  Leg 1 is an EXPLICIT `CONTINUE AFTER <negative> SECONDS`, which by
      *> §2023:14.9.9.4 1 a/b sets the value to 0 AND, checking being enabled by the >>TURN directive above, sets
      *> EC-CONTINUE-LESS-THAN-ZERO — reported by FUNCTION EXCEPTION-STATUS as a "31-character, left-justified,
      *> alphanumeric character string that is the exception-name" (§2023:15.33.3 RV1, 26 name characters and 5
      *> spaces.  Leg 2 clears it, and §2023:15.33.3 1's last sentence fixes the cleared answer: "If the last
      *> exception status indicates no exception, alphanumeric spaces are returned."  Only then do the implicit
      *> sites run.  The closing silence is therefore a MEASUREMENT taken with a facility proven to answer, not
      *> the quiet of an unarmed gate.
      *> THE IMPLICIT SITES, each named by the clause that creates it:
      *>   §2023:14.9.19.4 4 — NEXT SENTENCE "control is transferred to an implicit CONTINUE statement immediately
      *>     preceding the next separator period" (an archaic form, Annex F.1 — still conforming at 2023).
      *>   §2023:14.9.14.4 5 a — EXIT PERFORM "causes control to be passed to an implicit CONTINUE statement
      *>     immediately following the END-PERFORM phrase".
      *>   §2023:14.9.14.4 6 — EXIT PARAGRAPH "causes control to be passed to an implicit CONTINUE statement
      *>     immediately following the last explicit statement of the current paragraph".
      *> Each site prints a marker on the far side of it, which is (b); the closing EXCEPTION-STATUS is (a).
      >>TURN EC-CONTINUE-LESS-THAN-ZERO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CTI01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1C-NEG PIC S9V9 VALUE -0.5.
       01 L1C-I   PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           CONTINUE AFTER L1C-NEG SECONDS.
           DISPLAY "ARMED  =[" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           DISPLAY "CLEARED=[" FUNCTION EXCEPTION-STATUS "]".
           IF L1C-I = 0 THEN NEXT SENTENCE ELSE DISPLAY "NEXTSNT=ELSE-TAKEN".
           DISPLAY "NEXTSNT=REACHED".
           PERFORM UNTIL L1C-I > 9
               ADD 1 TO L1C-I
               IF L1C-I = 3 EXIT PERFORM END-IF
           END-PERFORM.
           DISPLAY "EXITPFM=" L1C-I.
           PERFORM L1C-EXITP.
           DISPLAY "SILENT =[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
       L1C-EXITP.
           DISPLAY "EXITPAR=BEFORE".
           EXIT PARAGRAPH.
           DISPLAY "EXITPAR=NOT-REACHED".
END PROGRAM L1CTI01.
*>--- test
*> id: altkey_suppress_when
*> rules: [SR-14.9.9.3-1, GR-14.9.41.4-16, GR-14.9.41.4-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:12.4.5.6 SUPPRESS WHEN phrase of the ALTERNATE RECORD KEY clause
      *> (COBOL-2023; Introduction p.27 / Annex E.3.3 item 42). literal-1 is the
      *> key suppression value: when a record's alternate key equals it, that
      *> record's ALTERNATE access path is withheld (§2023:12.4.5.6.4 GR6) and the
      *> record "is not considered to exist" for READ/START on that key (GR6 NOTE)
      *> — but the record itself, and its PRIME-key path, are unaffected.
      *> Record 02 has alternate key "XX" = the suppression value. Reading on the
      *> ALTERNATE key returns only 01 and 03; reading on the PRIME key returns
      *> all three (01, 02, 03). Greenfield-only (the legacy has no SUPPRESS WHEN).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTSUPWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "altkey-suppress-when.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT WITH DUPLICATES
                   SUPPRESS WHEN "XX"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-FS  PIC X(2).
       01 WS-EOF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01" TO R-KEY. MOVE "AA" TO R-ALT. WRITE R.
           MOVE "02" TO R-KEY. MOVE "XX" TO R-ALT. WRITE R.
           MOVE "03" TO R-KEY. MOVE "BB" TO R-ALT. WRITE R.
           CLOSE F.
           OPEN INPUT F.
           DISPLAY "ALTERNATE-KEY WALK (02/XX suppressed):".
           MOVE LOW-VALUES TO R-ALT.
           START F KEY IS >= R-ALT
               INVALID KEY CONTINUE
           END-START.
           PERFORM UNTIL WS-EOF = 1
               READ F NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "  KEY=" R-KEY " ALT=" R-ALT
               END-READ
           END-PERFORM.
           CLOSE F.
           MOVE 0 TO WS-EOF.
           OPEN INPUT F.
           DISPLAY "PRIME-KEY WALK (all three present):".
           PERFORM UNTIL WS-EOF = 1
               READ F NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "  KEY=" R-KEY
               END-READ
           END-PERFORM.
           CLOSE F.
           GOBACK.
END PROGRAM ALTSUPWHEN.
*>--- test
*> id: pb138_continue_after
*> rules: [SR-14.9.9.3-1, GR-14.9.9.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB138 - CONTINUE AFTER whole. (1) The 14.6.13.1.4 nonfatal DISPATCH: a negative interval
      *> under CHECKING ON runs the matching USE declarative - BOTH handler lines print (the old site
      *> recorded the status and never dispatched; the generated handler pc was dead code) - and execution
      *> resumes (AFTER-NEG). (2) The m=0 truncation runs in the interval's OWN domain: 0.99999999999999999
      *> (17 nines - its binary64 image is exactly 1.0) suspends ZERO seconds per GR1's implicit COMPUTE
      *> without ROUNDED; the conformance runner's timeout would catch a 1-second regression, and the
      *> emitted site hands the exactly-truncated seconds beside the full-precision sign value.
      >>TURN EC-CONTINUE-LESS-THAN-ZERO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NEG PIC S9V9 VALUE -0.5.
       01 W-FRAC PIC 9V9(17) VALUE 0.99999999999999999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-CONTINUE-LESS-THAN-ZERO.
       H-1.
           DISPLAY "HANDLER-A"
           CONTINUE
           DISPLAY "HANDLER-B".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN.
           CONTINUE AFTER W-NEG SECONDS
           DISPLAY "AFTER-NEG"
           CONTINUE AFTER W-FRAC SECONDS
           DISPLAY "AFTER-FRAC"
           GOBACK.
END PROGRAM CA1.
*>--- test
*> id: ec_range_search
*> rules: [SR-14.9.9.3-1, SR-14.9.9.3-2, GR-14.9.37.4-4, GR-14.9.37.4-9]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> EC-RANGE-SEARCH-INDEX / EC-RANGE-SEARCH-NO-MATCH (ISO §2023:14.9.37.4 GR4 and GR9; §2023:14.6.13.1.6 Nonfatal). A serial
      *> SEARCH whose INITIAL index is < 1 or > the highest permissible occurrence sets SEARCH-INDEX (GR4 — this also
      *> fixes a latent bug: the initial index < 1 now goes to AT END/unsuccessful, not a phantom occurrence 0). A scan
      *> that advances past the last occurrence with no WHEN satisfied sets NO-MATCH (GR4, its last sentence; SEARCH ALL: GR9,
      *> its last-but-one sentence). A SUCCESSFUL search sets neither. Observed via FUNCTION EXCEPTION-STATUS under
      *> >>TURN EC-RANGE CHECKING ON (the level-2 parent enables both level-3 names). The AT END phrase is taken on the
      *> unsuccessful path (GR1 b).
      >>TURN EC-RANGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-RNG-SR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 3 TIMES INDEXED BY IX.
       01 WS-KT.
          05 WS-KE OCCURS 3 TIMES ASCENDING KEY IS WS-K INDEXED BY KX.
             10 WS-K PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO WS-E (1).
           MOVE 6 TO WS-E (2).
           MOVE 7 TO WS-E (3).
           MOVE 1 TO WS-K (1).
           MOVE 3 TO WS-K (2).
           MOVE 5 TO WS-K (3).
      *> successful serial search: WHEN body runs, no EC set.
           SET IX TO 1.
           SEARCH WS-E
               WHEN WS-E (IX) = 6 DISPLAY "FOUND-AT-2"
           END-SEARCH.
           DISPLAY "AFTER-MATCH[" FUNCTION EXCEPTION-STATUS "]".
      *> serial, initial index 0 (< 1): SEARCH-INDEX + AT END.
           SET IX TO 0.
           SEARCH WS-E AT END DISPLAY "ATEND-LOW"
               WHEN WS-E (IX) = 9 CONTINUE
           END-SEARCH.
           DISPLAY "LOW[" FUNCTION EXCEPTION-STATUS "]".
      *> serial, initial index 4 (> max 3): SEARCH-INDEX + AT END.
           SET IX TO 4.
           SEARCH WS-E AT END DISPLAY "ATEND-HIGH"
               WHEN WS-E (IX) = 5 CONTINUE
           END-SEARCH.
           DISPLAY "HIGH[" FUNCTION EXCEPTION-STATUS "]".
      *> serial, valid start, no match: advance off end -> NO-MATCH + AT END.
           SET IX TO 1.
           SEARCH WS-E AT END DISPLAY "ATEND-NM"
               WHEN WS-E (IX) = 9 CONTINUE
           END-SEARCH.
           DISPLAY "NM[" FUNCTION EXCEPTION-STATUS "]".
      *> SEARCH ALL, no key match: NO-MATCH (GR9) + AT END (GR1 b).
           SEARCH ALL WS-KE AT END DISPLAY "ATEND-ALL"
               WHEN WS-K (KX) = 9 CONTINUE
           END-SEARCH.
           DISPLAY "ALL-NM[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
END PROGRAM EC-RNG-SR.
*>--- test
*> id: continue_after
*> rules: [SR-14.9.9.3-2, GR-14.9.9.4-1, FMT-14.9.9.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> CONTINUE AFTER arithmetic-expression SECONDS (ISO §2023:14.9.9, COBOL-2023): a timed pause. A negative interval
      *> is forced to 0 (GR1a) and, when EC-CONTINUE-LESS-THAN-ZERO checking is enabled, sets that nonfatal
      *> exception (GR1b) then continues. Observed via FUNCTION EXCEPTION-STATUS (a 31-char left-justified name).
      >>TURN EC-CONTINUE-LESS-THAN-ZERO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONT-AFTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9 VALUE -3.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A".
           CONTINUE AFTER 0 SECONDS.
           DISPLAY "B".
           CONTINUE AFTER WS-N SECONDS.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           GOBACK.
END PROGRAM CONT-AFTER.
