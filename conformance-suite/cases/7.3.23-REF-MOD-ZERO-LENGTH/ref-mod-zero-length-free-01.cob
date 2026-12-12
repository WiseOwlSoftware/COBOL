*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: ref-mod-zero-length-malformed
*> rules: [FMT-7.3.23.2]
*> portable: unverified
*>---
*> VCR 30 (ISO §2023:7.3.23.2): >>REF-MOD-ZERO-LENGTH's operand is ON or OFF (ON is not
*> underlined in the printed format, so a bare directive selects it) — any other operand
*> is COBOL1911, the ONE malformed-operand producer §2023:7.3.3 SR6 earns for the whole
*> §2023:7.3 family (kb/Work PB794, which retired this directive's own COBOL1576).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMZLMAL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
       MAIN.
      *> the malformed operand: neither ON nor OFF
       >>REF-MOD-ZERO-LENGTH MAYBE
           DISPLAY W(2:3)
           STOP RUN.
*>--- test
*> id: pb1380_renames_ref_mod_zero_length
*> rules: [GR-7.3.23.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1380 - the REF-MOD-ZERO-LENGTH directive (ISO 7.3.23)
      *> over a reference-modified level-66 RENAMES entry, in all three
      *> states. 7.3.23.3 GR1: "When this directive is omitted or is
      *> specified as off, then when reference-modification results in a
      *> zero-length data item, the exception condition EC-BOUND-REF-MOD
      *> is raised"; 8.4.3.3.4 GR5c: "However, when the REF-MOD-ZERO-LENGTH
      *> directive is in effect, a zero-length result is allowed." A
      *> THROUGH alias is an alphanumeric group item (13.18.45.4 GR2) and
      *> a no-THROUGH alias takes data-name-2's attributes (GR1), so both
      *> are identifier-1 of 8.4.3.3.3 SR1 like any other item. Before the
      *> fix the reference modifier on an alias was DROPPED: no leg below
      *> raised, and Z2 overwrote the whole span with "Z".
      *> Omitted:  Z1 RN(1:N) sender, Z2 RN(2:N) receiver, Z3 RA(1:N)
      *>           sender each raise (N = 0); the declarative reports it
      *>           and RESUME AT NEXT STATEMENT leaves T and G unchanged.
      *>           Z4 RN(2:3) is non-zero and raises nothing -> GGH.
      *> ON:       Z5 RN(2:N) receiver and Z6 RN(1:N) sender raise
      *>           nothing; Z5 stores into no position (G unchanged) and
      *>           Z6's zero-length sender space-fills T.
      *> OFF:      Z7 S(1:N) and Z8 RN(1:N) raise again.
      >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1380-RENAMES-ZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 S PIC X(5) VALUE "ABCDE".
       01 T PIC X(6) VALUE "------".
       01 G.
          05 G1 PIC X(3) VALUE "GGG".
          05 G2 PIC X(3) VALUE "HHH".
       66 RN RENAMES G1 THRU G2.
       66 RA RENAMES G2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "  CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "Z1".
           MOVE RN (1:N) TO T.
           DISPLAY "  T=[" T "]".
           DISPLAY "Z2".
           MOVE "Z" TO RN (2:N).
           DISPLAY "  G=[" G "]".
           DISPLAY "Z3".
           MOVE RA (1:N) TO T.
           DISPLAY "  T=[" T "]".
           DISPLAY "Z4".
           MOVE RN (2:3) TO T.
           DISPLAY "  T=[" T "]".
       >>REF-MOD-ZERO-LENGTH ON
           DISPLAY "Z5".
           MOVE "Z" TO RN (2:N).
           DISPLAY "  G=[" G "]".
           DISPLAY "Z6".
           MOVE RN (1:N) TO T.
           DISPLAY "  T=[" T "]".
       >>REF-MOD-ZERO-LENGTH OFF
           DISPLAY "Z7".
           MOVE S (1:N) TO T.
           DISPLAY "Z8".
           MOVE RN (1:N) TO T.
           GOBACK.
END PROGRAM PB1380-RENAMES-ZL.
*>--- test
*> id: pb1004_gr14_implicit_push_pop_all
*> rules: [GR-7.3.23.3-1, GR-14.9.28.4-14]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1004 - the implicit PUSH ALL / POP ALL that 14.9.28.4 GR14
      *> places around an exception-checking PERFORM's handlers saves and
      *> restores EVERY directive state, not only TURN. Before PB1004 the binder
      *> modelled only the TURN OFF ALL floor, so a directive written in a WHEN
      *> phrase stayed in force after END-PERFORM (L1 printed NONE, L3 OVF=1).
      *>
      *> THE RULES:
      *>   14.9.28.4 GR14 - "An implicit PUSH ALL followed by TURN OFF ALL is
      *>     assumed at the end of imperative-statement-1. Immediately preceding
      *>     the END PERFORM phrase, there is an implicit POP ALL ..."
      *>   7.3.22.4 GR2 - "If ALL is specified, the state of all of the
      *>     directives other than EVALUATE, IF, PAGE, POP, or PUSH are saved."
      *>   7.3.20.4 GR3 - POP ALL restores every directive state "previously
      *>     stored by a PUSH directive and ... not removed by a POP directive".
      *>   7.3.23.3 GR1 - REF-MOD-ZERO-LENGTH omitted or OFF: a zero-length
      *>     reference modification raises EC-BOUND-REF-MOD.
      *> THE OBSERVATIONS: R is RAISED when the probe PERFORM's WHEN
      *> EC-BOUND-REF-MOD caught S(1:N) with N = 0 (the directive is OFF there),
      *> NONE when the reference modification was allowed (ON); the handler
      *> RESUMEs, since EC-BOUND-REF-MOD is fatal. OVF counts the
      *> STRING overflows the USE declarative saw (14.6.13.1.4: unchecked, it
      *> is as if the exception did not occur).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES:
      *>   L1 R=RAISED  REF-MOD-ZERO-LENGTH ON is written in a WHEN phrase,
      *>                after the implicit PUSH ALL; the implicit POP ALL before
      *>                END-PERFORM restores the omitted (OFF) state.
      *>   L2 R=NONE    CONTROL: the same directive written in imperative-
      *>                statement-1 is BEFORE the PUSH ALL, so it is part of the
      *>                saved state and the POP ALL restores it - ON.
      *>   L3 OVF=0     the TURN sibling: a TURN ... CHECKING ON in a WHEN
      *>                phrase is discarded by the same POP ALL, so the STRING
      *>                after END-PERFORM is unchecked (7.3.25.4 GR1 default).
      *>                (That TURN also draws the 7.3.25.3 SR5 warning.)
      *> Directives sit at COLUMN 8 (column 7 is the fixed-form indicator area).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1004G14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(3).
       01 S PIC X(5) VALUE "ABCDE".
       01 N PIC 9 VALUE 0.
       01 R PIC X(6).
       01 OVF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-OVF SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D-OVF-P.
           ADD 1 TO OVF.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
       >>REF-MOD-ZERO-LENGTH ON
               CONTINUE
           END-PERFORM
           MOVE "NONE" TO R
           PERFORM
               MOVE S(1:N) TO WS-D
           WHEN EC-BOUND-REF-MOD
               MOVE "RAISED" TO R
               RESUME NEXT STATEMENT
           END-PERFORM
           DISPLAY "L1 R=" R

           PERFORM
       >>REF-MOD-ZERO-LENGTH ON
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
               CONTINUE
           END-PERFORM
           MOVE "NONE" TO R
           PERFORM
               MOVE S(1:N) TO WS-D
           WHEN EC-BOUND-REF-MOD
               MOVE "RAISED" TO R
               RESUME NEXT STATEMENT
           END-PERFORM
           DISPLAY "L2 R=" R
       >>REF-MOD-ZERO-LENGTH OFF

           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
       >>TURN EC-OVERFLOW-STRING CHECKING ON
               CONTINUE
           END-PERFORM
           MOVE 0 TO OVF
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           DISPLAY "L3 OVF=" OVF
           GOBACK.
END PROGRAM PB1004G14.
*>--- test
*> id: ref_mod_zero_length
*> rules: [GR-7.3.23.3-1, GR-8.4.3.3.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> REF-MOD-ZERO-LENGTH directive (ISO/IEC 1989:2023 §2023:7.3.23; §2023:8.4.3.3.4 GR5c;
      *> Annex E.3.3 item 23). When the directive is ON a reference-modification result
      *> MAY be zero-length: WS-X(3:0) is allowed WITHOUT raising EC-BOUND-REF-MOD, even
      *> under >>TURN EC-BOUND-REF-MOD CHECKING ON (the zero-length source MOVEd to the
      *> 5-char receiver space-fills it; EXCEPTION-STATUS stays clear). The directive
      *> relaxes ONLY the zero-length aspect (§2023:8.4.3.3.4 GR5c "the result may also be
      *> zero") — an out-of-range leftmost WS-X(7:2) (7 > the 5-position size) STILL
      *> raises the fatal EC-BOUND-REF-MOD, which the USE AFTER EXCEPTION declarative
      *> reports and RESUME AT NEXT STATEMENT continues past (WS-Z unchanged).
      >>REF-MOD-ZERO-LENGTH ON
      >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD-ZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "HELLO".
       01 WS-Y PIC X(5) VALUE "-----".
       01 WS-Z PIC X(2) VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE WS-X (3:0) TO WS-Y.
           DISPLAY "Y=[" WS-Y "]".
           DISPLAY "S1=" FUNCTION EXCEPTION-STATUS.
      *> the RECEIVING half (review V31): a figurative store into a zero-length
      *> slice is a NO-OP (14.9.25.4 GR1 - the receiver is left unchanged),
      *> never a raise while the directive is ON (8.4.3.3.4 GR5c). Before the
      *> V31 fix the WriteFill arm dropped AllowZeroLength and raised here.
           MOVE SPACES TO WS-X (3:0).
           DISPLAY "X=[" WS-X "]".
           DISPLAY "S2=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-X (7:2) TO WS-Z.
           DISPLAY "Z=[" WS-Z "]".
           GOBACK.
END PROGRAM REFMOD-ZL.
