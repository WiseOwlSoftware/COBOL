*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb351-search-when-conditional
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
      *> kb/Work PB351 (row FMT-14.9.37.2). ISO 14.9.37.2 writes imperative-statement-2 after WHEN condition-1,
      *> and 14.5.1: "Any statement with a conditional phrase that is not terminated by its explicit scope
      *> terminator is a conditional statement" - so an IF with no END-IF there is a conditional statement where
      *> only an imperative statement is admitted. Refused COBOL2796 at every edition (the rule is the same
      *> in all four).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB351NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 T.
          05 K PIC 9 OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123" TO T.
           SET IX TO 1.
           SEARCH K
               AT END DISPLAY "NOT-FOUND"
               WHEN K (IX) = 2
                   IF N = 1 DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb446-search-all-key-phrase
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.37.2 Format 2 (rendered, PDF page 750): SEARCH ALL identifier-1 [ AT END ... ] WHEN ...
*> - there is no KEY phrase in either SEARCH format; the key is declared by the OCCURS clause (§2023:14.9.37.3 SR7).
*> The grammar used to admit a home-grown `KEY IS data-name` phrase that NO binder read, so the phrase was
*> accepted and silently discarded. Refused at every edition. COBOL2269 (kb/Work PB446).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB446SAKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       PROCEDURE DIVISION.
           SEARCH ALL E KEY IS K AT END DISPLAY "NONE"
              WHEN K (IX) = 03 DISPLAY "HIT"
           END-SEARCH
           STOP RUN.
*>--- test
*> id: pb446-search-all-second-when
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.37.2 Format 2 (rendered, PDF page 750): the ellipsis sits on the [ AND ... ] bracket, not
*> on the WHEN brace (§2023:5.2.7), so a SEARCH ALL has exactly ONE WHEN phrase whose AND phrase repeats. The grammar
*> used to admit N WHEN phrases (measured: this program printed HIT3). Refused at every edition. COBOL2269
*> (kb/Work PB446).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB446SA2W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       PROCEDURE DIVISION.
           SEARCH ALL E AT END DISPLAY "NONE"
              WHEN K (IX) = 05 DISPLAY "HIT5"
              WHEN K (IX) = 03 DISPLAY "HIT3"
           END-SEARCH
           STOP RUN.
*>--- test
*> id: pb446-search-at-end-next-sentence
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.37.2 (both formats): [ AT END imperative-statement-1 ] - NEXT SENTENCE is not a statement
*> but a phrase, printed in exactly three places: IF Format 2's THEN/ELSE (§2023:14.9.19.2) and the WHEN body of both
*> SEARCH formats. An AT END NEXT SENTENCE used to compile. Refused at every edition. COBOL2269 (kb/Work PB446).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB446AENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       PROCEDURE DIVISION.
           SET IX TO 1
           SEARCH E AT END NEXT SENTENCE
              WHEN K (IX) = 09 DISPLAY "HIT".
           DISPLAY "TAIL".
           STOP RUN.
*>--- test
*> id: pb446-search-when-next-sentence-mixed
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.37.2 Format 1: WHEN condition-1 { imperative-statement-2 | NEXT SENTENCE } - a BRACE, so
*> exactly one alternative is written (§2023:5.2.6.3); NEXT SENTENCE followed by another statement in the same WHEN
*> body is neither. Refused at every edition. COBOL2269 (kb/Work PB446).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB446WNSMX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       PROCEDURE DIVISION.
           SET IX TO 1
           SEARCH E AT END DISPLAY "NONE"
              WHEN K (IX) = 03 NEXT SENTENCE DISPLAY "TAIL".
           STOP RUN.
*>--- test
*> id: pb5773-search-all-when-parenthesized-condition-name
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
*> kb/Work PB5773 (row FMT-14.9.37.2; §1985:VI.6.22.2). Format 2's WHEN is data-name-1 IS EQUAL TO
*> {identifier-3 | literal-1 | arithmetic-expression-1} or condition-name-1, and its AND phrase the same: the
*> printed format has no parenthesis, and only Format 1's condition-1 "may be any conditional expression"
*> (§2023:14.9.37.3 SR6). A parenthesized WHEN is refused COBOL1757 at every edition, naming the parenthesis.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5773B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 TIMES ASCENDING KEY IS K1 INDEXED BY IX.
             10 K1 PIC X.
                88 CN VALUE "B".
             10 K2 PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "A1B2C3" TO TBL.
           SEARCH ALL ENT
               AT END DISPLAY "END"
               WHEN ((CN (IX)))
                   DISPLAY "HIT " K2 (IX)
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb5773-search-all-when-parenthesized-relation
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
*> kb/Work PB5773 (row FMT-14.9.37.2; §1985:VI.6.22.2). Format 2's WHEN is data-name-1 IS EQUAL TO
*> {identifier-3 | literal-1 | arithmetic-expression-1} or condition-name-1, and its AND phrase the same: the
*> printed format has no parenthesis, and only Format 1's condition-1 "may be any conditional expression"
*> (§2023:14.9.37.3 SR6). A parenthesized WHEN is refused COBOL1757 at every edition, naming the parenthesis.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5773A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 TIMES ASCENDING KEY IS K1 INDEXED BY IX.
             10 K1 PIC X.
                88 CN VALUE "B".
             10 K2 PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "A1B2C3" TO TBL.
           SEARCH ALL ENT
               AT END DISPLAY "END"
               WHEN (K1 (IX) = "B")
                   DISPLAY "HIT " K2 (IX)
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb909-search-all-not-at-end
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.37.2 Format 2 (all) prints "SEARCH ALL identifier-1 [ AT END imperative-statement-1 ]"
*> and no NOT AT END phrase - the SECOND arm of the same refusal as Format 1 (the binder has one helper for
*> both, so they cannot disagree). It used to be a COBOL1756 deferral and a run-unit abort. §2023:4.2.2;
*> every edition refuses. COBOL2269 (kb/Work PB909).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB909NSAE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E PIC 9(2) OCCURS 3 ASCENDING KEY E INDEXED BY IX.
       PROCEDURE DIVISION.
           SEARCH ALL E
              AT END DISPLAY "NONE"
              NOT AT END DISPLAY "FOUND"
              WHEN E(IX) = 99 DISPLAY "HIT"
           END-SEARCH
           STOP RUN.
*>--- test
*> id: pb909-search-not-at-end
*> rules: [FMT-14.9.37.2]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.37.2 Format 1 (serial) prints "[ AT END imperative-statement-1 ]" and no NOT AT END
*> phrase. The grammar's shared at-end clause admits the vendor NOT AT END branch, which used to bind to the
*> DEFERRAL carrier: a COBOL1756 warning, then a run-unit abort when the SEARCH ran. §2023:4.2.2 makes the
*> compile-time indication of a general-format violation mandatory; every edition refuses. COBOL2269
*> (kb/Work PB909).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB909NSNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E PIC 9(2) OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
           SET IX TO 1
           SEARCH E
              AT END DISPLAY "NONE"
              NOT AT END DISPLAY "FOUND"
              WHEN E(IX) = 99 DISPLAY "HIT"
           END-SEARCH
           STOP RUN.
*>--- test
*> id: pb6096-search-all-no-when
*> rules: [FMT-14.9.37.2, 1985-FMT-VI.6.22.2]
*> portable: unverified
*>---
*> kb/Work PB6096. §2023:14.9.37.2 Format 2 prints exactly one WHEN phrase, required (§1985:VI.6.22.2 likewise). A SEARCH ALL
*> whose sentence ends after the AT END phrase is refused at every edition. WHAT THIS PINS: the refusal names the missing
*> WHEN phrase (COBOL2269, 'with no WHEN phrase'), not a DISPLAY statement that 'ends before this token'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6096SAW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K1 INDEXED BY IX.
              10 K1 PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E AT END DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb6096-search-no-when
*> rules: [FMT-14.9.37.2, 1985-FMT-VI.6.22.2]
*> portable: unverified
*>---
*> kb/Work PB6096. §2023:14.9.37.2 Format 1 prints `{ WHEN condition-1 { imperative-statement-2 | NEXT SENTENCE } } ...`
*> with the WHEN brace unbracketed, and §1985:VI.6.22.2 prints it the same way: a SEARCH carries at least one WHEN
*> phrase. This SEARCH has an AT END phrase and then END-SEARCH, so it is refused at every edition. WHAT THIS PINS: the
*> refusal names the missing WHEN phrase (COBOL2269, 'with no WHEN phrase'), not the bare COBOL0001 'unexpected END-SEARCH'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6096SW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K1 INDEXED BY IX.
              10 K1 PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH E AT END DISPLAY "X"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: ca36_search_range_dispatch
*> rules: [GR-14.9.37.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      >>TURN EC-RANGE CHECKING ON
      *> CA36 (CONFORMANCE-FIX-QUEUE): with EC-RANGE checking ON, a SEARCH that ends unsuccessfully and has NO AT END
      *> phrase must transfer to an applicable exception-processing statement (ISO 14.9.37.4 GR1b2) — here the USE
      *> AFTER EXCEPTION CONDITION EC-RANGE-SEARCH-NO-MATCH declarative. No element equals 9, so the scan advances
      *> past occurrence 3 (GR6) and EC-RANGE-SEARCH-NO-MATCH is set; AT END is absent -> the declarative runs
      *> ("DECL-RAN"); it is Nonfatal (Table 13) and returns normally, so control transfers to the end of the SEARCH
      *> and execution continues ("AFTER-SEARCH"). Pre-fix the SEARCH set the EC status but never DISPATCHED it, so
      *> the declarative was skipped and only "AFTER-SEARCH" printed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA36.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9 OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-SEARCH-NO-MATCH.
       H-PARA.
           DISPLAY "DECL-RAN".
       END DECLARATIVES.
       M-SEC SECTION.
       M-PARA.
           MOVE 1 TO E(1)
           MOVE 2 TO E(2)
           MOVE 3 TO E(3)
           SET IX TO 1
           SEARCH E WHEN E(IX) = 9 CONTINUE END-SEARCH
           DISPLAY "AFTER-SEARCH"
           GOBACK.
END PROGRAM CA36.
