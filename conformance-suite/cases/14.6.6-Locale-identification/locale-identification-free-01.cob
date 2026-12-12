*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb64t1_set_locale_categories
*> rules: [GR-14.6.6-1, GR-14.6.6-3, GR-14.9.39.4-22, GR-14.9.39.4-23, GR-14.9.39.4-25]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.9.39 Format 11 (set-locale) — `SET LOCALE {category… | USER-DEFAULT} TO {locale-name | USER-DEFAULT |
      *> SYSTEM-DEFAULT}` over the run unit's ONE locale state (8.2.1; 14.6.6) — increment T1 of
      *> docs/rearchitecture/DESIGN-locale-facility.md (kb/Work PB64; Annex A.4.9 item 9).
      *>
      *> The printed format's category brace carries CHOICE INDICATORS (5.2.6.4): one or more categories, each at most
      *> once, in ANY order — so `SET LOCALE LC_NUMERIC LC_TIME TO ES` is one statement naming two categories (a scalar
      *> category model would reject it). The harness pins the user AND system defaults to the root.
      *>
      *> What each line proves:
      *>   START   — at run-unit activation every category is the user default (14.6.6 r1): root order, "nz" > "ñu".
      *>   OTHERS  — 14.6.6 r3 / 14.9.39.4 GR23a: switching LC_NUMERIC and LC_TIME (two categories, order-free) leaves
      *>             LC_COLLATE UNCHANGED — the relation still answers the root order.
      *>   COLLATE — switching LC_COLLATE to ES makes n-tilde a primary after n: "nz" < "ñu".
      *>   REORDER — the same statement with the categories in the other order and LC_COLLATE among them; LC_ALL
      *>             beside a named category is two different alternatives (redundant, legal).
      *>   SYSDEF  — GR23c: LC_ALL TO SYSTEM-DEFAULT → the root order again.
      *>   USERDEF — GR22: `SET LOCALE USER-DEFAULT TO ES` sets the USER DEFAULT; the categories already current do
      *>             NOT move (r1 made them a copy at activation) — still root …
      *>   FROMUD  — … until GR23b `SET LOCALE LC_COLLATE TO USER-DEFAULT` takes LC_COLLATE from the (now Spanish)
      *>             user default: "nz" < "ñu".
      *>   GR25    — each category stays until another SET names it: LC_ALL TO SYSTEM-DEFAULT then LC_TIME TO ES
      *>             leaves LC_COLLATE at the root.
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1CATS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X(2) VALUE "nz".
       01  B               PIC X(2) VALUE "ñu".
       01  VERDICT         PIC X.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM CMP
           DISPLAY "START=" VERDICT
           SET LOCALE LC_NUMERIC LC_TIME TO ES
           PERFORM CMP
           DISPLAY "OTHERS=" VERDICT
           SET LOCALE LC_COLLATE TO ES
           PERFORM CMP
           DISPLAY "COLLATE=" VERDICT
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           SET LOCALE LC_TIME LC_COLLATE LC_ALL TO ES
           PERFORM CMP
           DISPLAY "REORDER=" VERDICT
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           PERFORM CMP
           DISPLAY "SYSDEF=" VERDICT
           SET LOCALE USER-DEFAULT TO ES
           PERFORM CMP
           DISPLAY "USERDEF=" VERDICT
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           PERFORM CMP
           DISPLAY "FROMUD=" VERDICT
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           SET LOCALE LC_TIME TO ES
           PERFORM CMP
           DISPLAY "GR25=" VERDICT
           GOBACK.
       CMP.
           IF A < B MOVE "<" TO VERDICT ELSE MOVE ">" TO VERDICT END-IF.
END PROGRAM PB64T1CATS.
*>--- test
*> id: pb64t1_ec_locale_missing
*> rules: [GR-14.6.6-4, GR-14.9.39.4-24]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.9.39.4 GR24 — "If the locale specified by locale-name-1 is not available, the EC-LOCALE-MISSING
      *> exception condition is set to exist" — and 8.2.1 / 12.3.7.4 GR5 for a NAMED IS LOCALE collating sequence whose
      *> locale is not available at the point of use (DESIGN-locale-facility L1 item 4: availability is a RUN-TIME
      *> property — the compiler never resolves an external identification, so the program compiles). Table 13
      *> (14.6.13.1.6) makes EC-LOCALE-MISSING FATAL; with checking on the USE declarative observes it and RESUME AT
      *> NEXT STATEMENT continues (kb/Work PB64 T1).
      *>
      *> ⛔ THE POINT IS THAT THE CONDITION IS OBSERVED, not merely registered (DESIGN-locale-facility 4.10): a
      *> registered exception-name with no raise site is a zero-fan-out result that reads as coverage.
      *>
      *> What each line proves:
      *>   HANDLED #1 / SET  — SET LOCALE LC_COLLATE TO XX (an external identification no environment provides)
      *>                       raises; the statement is unsuccessful, so the current collation is still the root
      *>                       ("nz" > "ñu").
      *>   HANDLED #2 / NAMED — a relation under the PROGRAM COLLATING SEQUENCE bound to the missing locale (ALPHABET
      *>                       BAD IS LOCALE XX) raises AT USE; the IF statement is interrupted (14.6.13.1.3 #5 — the
      *>                       declarative runs, RESUME AT NEXT STATEMENT), so VERDICT keeps its initial "?" — displayed
      *>                       to prove the statement did not silently complete.
      *>   GOOD              — a declared locale that IS available (ES) switches without any condition.
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1MISS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS BAD.
       SPECIAL-NAMES.
           ALPHABET BAD IS LOCALE XX
           ALPHABET CUR IS LOCALE
           LOCALE XX IS "xx-NOWHERE"
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X(2) VALUE "nz".
       01  B               PIC X(2) VALUE "ñu".
       01  VERDICT         PIC X VALUE "?".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET LOCALE LC_COLLATE TO XX
           DISPLAY "SET=done"
           IF A < B MOVE "<" TO VERDICT ELSE MOVE ">" TO VERDICT END-IF
           DISPLAY "NAMED=" VERDICT
           SET LOCALE LC_COLLATE TO ES
           DISPLAY "GOOD=done"
           GOBACK.
END PROGRAM PB64T1MISS.
*>--- test
*> id: pb64t1_sort_locale_snapshot
*> rules: [GR-14.6.6-5, SR-14.9.34.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.6.6 r5 — "For a SORT or MERGE statement specifying an alphabet-name associated with a locale in the
      *> COLLATING SEQUENCE phrase, category LC_COLLATE in the associated locale is used for that statement. A locale
      *> switch during execution of a SORT or MERGE statement has no effect on the processing of that SORT or MERGE
      *> statement." (kb/Work PB64 T1 — the SORT snapshot rule owed with SET LOCALE; DESIGN-locale-facility §12 T3.)
      *>
      *> The alphabet CUR is the locale CURRENT at use (12.3.7.4 GR7e). The INPUT PROCEDURE of the FIRST sort switches
      *> LC_COLLATE to Spanish BETWEEN two RELEASEs — the sequence the sort phase uses is the one in effect when the
      *> SORT statement BEGAN (the harness's pinned root), so "ñu" sorts BEFORE "nz" (root: n-tilde is n + tilde, then
      *> u < z decides). The SECOND sort begins after the switch, so it uses Spanish: n-tilde is a primary after n and
      *> "nz" sorts before "ñu".
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1SNAP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE ES IS "es-ES".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "PB64T1SNAP.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC         PIC X(2).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG        PIC X.
       01  PASS            PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               COLLATING SEQUENCE IS CUR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           MOVE 2 TO PASS
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               COLLATING SEQUENCE IS CUR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           GOBACK.
       FEED.
           MOVE "nz" TO SORT-REC  RELEASE SORT-REC
           SET LOCALE LC_COLLATE TO ES
           MOVE "ñu" TO SORT-REC  RELEASE SORT-REC
           MOVE "na" TO SORT-REC  RELEASE SORT-REC.
       DRAIN.
           MOVE "N" TO EOF-FLAG
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SORT-FILE AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END PERFORM SHOW
               END-RETURN
           END-PERFORM.
       SHOW.
           IF SORT-REC = "nz" DISPLAY "PASS" PASS "=nz"
           ELSE IF SORT-REC = "na" DISPLAY "PASS" PASS "=na"
           ELSE DISPLAY "PASS" PASS "=n-tilde-u" END-IF END-IF.
END PROGRAM PB64T1SNAP.
*>--- test
*> id: pb64t4_locale_functions
*> rules: [GR-14.6.6-7, GR-14.6.6-8, AR-15.3-8, AR-15.51.3-1, RV-15.51.4-2, RV-15.51.4-3, RV-15.51.4-4, RV-15.51.4-5, AR-15.52.3-2, RV-15.52.4-1, RV-15.52.4-2, RV-15.52.4-3, AR-15.53.3-3, RV-15.53.4-2, RV-15.53.4-3, RV-15.54.4-2, RV-15.54.4-3, FMT-15.51.2, FMT-15.52.2, FMT-15.53.2, FMT-15.54.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 15.51 LOCALE-COMPARE, 15.52 LOCALE-DATE, 15.53 LOCALE-TIME, 15.54 LOCALE-TIME-FROM-SECONDS — increment T4 of
      *> docs/rearchitecture/DESIGN-locale-facility.md (kb/Work PB64; Annex A.4.9 items 2–5). A 2014 golden because
      *> LOCALE-TIME-FROM-SECONDS and TRIM are 2014 introductions; the 2002 edition of the other three is pinned by the
      *> construct rows. The harness pins the user default locale to the root; the program names its locales.
      *>
      *> What each line proves:
      *>   CMP-CUR  — 15.51.4 r3 "otherwise, the current locale is used": under the root, n-tilde is n + tilde, so
      *>              "nz" > "ñu" → ">".
      *>   CMP-ES   — locale-name-1: the Spanish ordering (CLDR es: n-tilde a primary after n) → "<".
      *>   CMP-SET  — the current locale after SET LOCALE LC_COLLATE TO ES — the same "<" (r3's "current locale" is
      *>              the run unit's LC_COLLATE, 14.6.6 r7).
      *>   CMP-EQ   — r2: trailing spaces are truncated, an all-space operand is one space → "ab" vs "ab   " is "=";
      *>              r5/r6 the one-character result.
      *>   CMP-FR   — 15.51.4 NOTE "not necessarily a character-by-character comparison": "côte" vs "coter" under
      *>              fr-FR — at the primary level cote = cote and r < e? no: "cote" vs "coter" — "côte" is the
      *>              shorter primary string, so it sorts FIRST: "<". (The root order agrees here, which is why the
      *>              Spanish pair above carries the locale-sensitivity proof; this line pins the accent being a
      *>              secondary difference only.)
      *>   DATE-ROOT / DATE-FR / DATE-JA — 15.52.4 r2: the date 2026-08-19 in the locale's d_fmt (DETERMINATION L10:
      *>              the culture's short date pattern) — invariant "08/19/2026", France "19/08/2026", Japan
      *>              "2026/08/19". r3: the length depends on the locale — LEN shows it.
      *>   TIME-ROOT / TIME-DE — 15.53.4 r2: 13:05:09 in the locale's t_fmt (L10: the long time pattern) —
      *>              invariant "13:05:09", Germany "13:05:09"; TIME-US — the US long time pattern carries the AM/PM
      *>              designator: "1:05:09 PM".
      *>   TIME-24 / TIME-99 — 15.53.3 r3: hours 00–24 and seconds 00–99 are THIS function's own ranges; "240000" and
      *>              "235999" format without error (a DateTime could not hold either).
      *>   SEC / SEC-FRAC / SEC-FR — 15.54: seconds past midnight in standard numeric time form per t_fmt: 47109 =
      *>              13:05:09; a fractional argument carries its fraction into the seconds (Annex D.31.4.5's
      *>              nanosecond note, a determination): 47109.25 → "13:05:09.25"; the named locale's pattern and
      *>              decimal separator (France: "13:05:09,25").
      *>   HANDLED/MISSING — 15.52.4 r1: a locale-name whose locale is unavailable sets EC-LOCALE-MISSING; with
      *>              checking on the declarative observes it and the statement is interrupted (R keeps "?").
      *>   ARG      — 15.52.3 r2: an invalid date is EC-ARGUMENT-FUNCTION (checking off here → the §2023:15.3 default,
      *>              an empty result, shown as "[]").
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T4FN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE ES IS "es-ES"
           LOCALE FR IS "fr-FR"
           LOCALE JA IS "ja-JP"
           LOCALE GER IS "de-DE"
           LOCALE USA IS "en-US"
           LOCALE XX IS "xx-NOWHERE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X(2) VALUE "nz".
       01  B               PIC X(2) VALUE "ñu".
       01  R               PIC X VALUE "?".
       01  D               PIC X(8) VALUE "20260819".
       01  T               PIC X(6) VALUE "130509".
       01  S               PIC X(20).
       01  N               PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "CMP-CUR=" FUNCTION LOCALE-COMPARE(A B)
           DISPLAY "CMP-ES=" FUNCTION LOCALE-COMPARE(A B ES)
           SET LOCALE LC_COLLATE TO ES
           DISPLAY "CMP-SET=" FUNCTION LOCALE-COMPARE(A B)
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           DISPLAY "CMP-EQ=" FUNCTION LOCALE-COMPARE("ab" "ab   ")
           DISPLAY "CMP-FR=" FUNCTION LOCALE-COMPARE("côte" "coter" FR)
           MOVE FUNCTION LOCALE-DATE(D) TO S
           DISPLAY "DATE-ROOT=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-DATE(D FR) TO S
           DISPLAY "DATE-FR=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-DATE(D JA) TO S
           DISPLAY "DATE-JA=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-DATE(D FR)) TO N
           DISPLAY "LEN=" N
           MOVE FUNCTION LOCALE-TIME(T) TO S
           DISPLAY "TIME-ROOT=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME(T GER) TO S
           DISPLAY "TIME-DE=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME(T USA) TO S
           DISPLAY "TIME-US=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME("240000") TO S
           DISPLAY "TIME-24=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME("235999") TO S
           DISPLAY "TIME-99=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(47109) TO S
           DISPLAY "SEC=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(47109.25) TO S
           DISPLAY "SEC-FRAC=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(47109.25 FR) TO S
           DISPLAY "SEC-FR=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-DATE(D XX) TO R
           DISPLAY "MISSING=" R
           MOVE FUNCTION LOCALE-DATE("20261399") TO S
           DISPLAY "ARG=[" FUNCTION TRIM(S) "]"
           GOBACK.
END PROGRAM PB64T4FN.
