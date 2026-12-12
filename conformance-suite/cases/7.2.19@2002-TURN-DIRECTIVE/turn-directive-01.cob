      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2tn01_default_checking_off
      *> rules: [2002-GR-7.2.19.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.3 GR1 - "The default TURN directive is '>>TURN
      *>   EC-ALL CHECKING OFF'." §2002:14.5.12.1: "By default, checking
      *>   is not enabled for any exception condition" and "if checking
      *>   for an exception that occurs is not enabled, no exception
      *>   condition is raised". No TURN precedes M1, so checking for
      *>   EC-OVERFLOW-STRING is off there.
      *> The STRING moves 7 characters into a 3-character receiver:
      *>   §2002:14.8.39.3 GR8a "No further data is transferred" after
      *>   ABC, GR8b "The EC-OVERFLOW-STRING exception condition is set
      *>   to exist", GR8c the ON OVERFLOW phrase, when specified, gets
      *>   control. EC-OVERFLOW-STRING is non-fatal (table 14, NF), so
      *>   §2002:14.5.12.1.3 "If it is not enabled, processing proceeds
      *>   as indicated for the statement": the USE declarative is NOT
      *>   executed and the last exception status keeps "no exception"
      *>   (set by SET LAST EXCEPTION TO OFF, §2002:14.5.12.1), for
      *>   which EXCEPTION-STATUS returns 31 spaces (§2002:15.28.2 RV1).
      *> M2 is the control: after >>TURN EC-OVERFLOW-STRING CHECKING ON
      *>   (§2002:7.2.19.3 GR4) the same STRING, with no ON OVERFLOW,
      *>   executes the declarative (§2002:14.5.12.1.3 GR2), which
      *>   sees EXCEPTION-STATUS = EC-OVERFLOW-STRING, and then execution
      *>   continues. It shows the declarative and the status can be
      *>   reached, so the default-off legs can fail.
      *> EXPECTED OUTPUT, DERIVED:
      *>   DEFAULT W-DST=[ABC] HIT=N         GR8a; declarative not run
      *>   DEFAULT STATUS=[<31 spaces>]       nothing raised (GR1)
      *>   DEFAULT ON-OVERFLOW                GR8c runs with checking off
      *>   DEFAULT STATUS2=[<31 spaces>]      still nothing raised
      *>   DECL [EC-OVERFLOW-STRING<13 sp>]   control: checking on
      *>   ENABLED HIT=Y                      execution continued
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-DST PIC X(3).
       01 W-HIT PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D1P.
           MOVE "Y" TO W-HIT
           DISPLAY "DECL [" FUNCTION EXCEPTION-STATUS "]".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           SET LAST EXCEPTION TO OFF
           MOVE SPACES TO W-DST
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-DST
           END-STRING
           DISPLAY "DEFAULT W-DST=[" W-DST "] HIT=" W-HIT
           DISPLAY "DEFAULT STATUS=[" FUNCTION EXCEPTION-STATUS "]"
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-DST
               ON OVERFLOW DISPLAY "DEFAULT ON-OVERFLOW"
           END-STRING
           DISPLAY "DEFAULT STATUS2=[" FUNCTION EXCEPTION-STATUS "]".
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       M2.
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-DST
           END-STRING
           DISPLAY "ENABLED HIT=" W-HIT
           GOBACK.
       END PROGRAM G2TN01.
      *>--- test
      *> id: g2trn02_ec_all
      *> rules: [2002-GR-7.2.19.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.3 GR2 - "If exception-name-1 EC-ALL is specified,
      *>   the effect is as if the same TURN directive were specified
      *>   containing all exception-names."
      *>   cite.py: OK  §2002:7.2.19.3 GR2
      *> Supporting: §2002:7.2.19.3 GR1 default >>TURN EC-ALL CHECKING
      *>   OFF; §2002:9.1.12 I-O status 1x -> EC-I-O-AT-END "set to
      *>   exist", with an AT END phrase "no USE procedure shall be
      *>   executed"; §2002:14.8.29.3 GR21 (I-O status '10', control to
      *>   the AT END imperative); §2002:8.4.1.2.3 GR2 a subscript above
      *>   the OCCURS maximum: "the EC-BOUND-SUBSCRIPT exception
      *>   condition is set to exist"; §2002:14.5.12.1 raised only when
      *>   enabled, then "the last exception status is set to indicate
      *>   that exception condition"; §2002:14.5.12.1.2 a fatal
      *>   condition with checking enabled and an applicable USE: "the
      *>   associated declarative is executed"; §2002:14.5.12.1.1 a
      *>   STOP statement "executed within the scope of the
      *>   declarative" is not normal completion, so no abnormal
      *>   termination follows; §2002:14.8.35.3 GR25; §2002:15.28.2 RV1.
      *>   Every one cite.py --check OK.
      *> No SIZE ERROR leg: with a SIZE ERROR phrase §2002:14.6.4 never
      *>   sets EC-SIZE-TRUNCATION to exist (only the no-phrase branch
      *>   does; §2002:E.15 "the raising of the EC-SIZE exception
      *>   condition is disabled for that statement"), so such a leg
      *>   cannot discriminate EC-ALL.
      *> DERIVATION. F1 is empty (every READ is at end), I = 5 >
      *> OCCURS 3.
      *>   1 before any TURN (GR1): AT END unchecked -> spaces.
      *>   >>TURN EC-ALL CHECKING ON = ON for every exception-name
      *>   (GR2), so two different level-2 families are enabled:
      *>   2 I-O -> EC-I-O-AT-END;
      *>   3 the MOVE to E(I) raises EC-BOUND-SUBSCRIPT, the EC-BOUND
      *>     declarative runs, shows it and STOPs.
      *> An implementation whose EC-ALL missed a family shows spaces on
      *> 2, or for BOUND never runs the declarative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TRN02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2TRN021.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND.
       B1.
           DISPLAY "3 BOUND [" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END
               DISPLAY "1 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
       >>TURN EC-ALL CHECKING ON
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "2 I-O [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
           MOVE "Z" TO E(I).
           DISPLAY "NOT REACHED".
           GOBACK.
       END PROGRAM G2TRN02.
      *>--- test
      *> id: g2trn04_on_enables_following
      *> rules: [2002-GR-7.2.19.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.3 GR4 - TURN ... CHECKING ON: enables checking for
      *>   the statements that follow; "if file-name-1 is specified,
      *>   checking is enabled only for exception conditions associated
      *>   with that file-name. If specified within a statement, the
      *>   TURN directive does not apply to that statement. Checking
      *>   remains enabled for every qualifying procedure division
      *>   statement and procedure division header that follows in the
      *>   compilation group until it is disabled by a TURN directive
      *>   with the OFF phrase."
      *>   cite.py: OK  §2002:7.2.19.3 GR4
      *> Supporting: §2002:7.2.19.3 GR1 default '>>TURN EC-ALL CHECKING
      *>   OFF'; §2002:9.1.12 an I-O status '1x' means "the associated
      *>   exception condition is set to exist" (EC-I-O-AT-END), and
      *>   with an AT END phrase "no USE procedure shall be executed";
      *>   §2002:14.8.29.3 GR21 (I-O status '10', control to the AT END
      *>   imperative); §2002:14.5.12.1 "the associated exception
      *>   conditions are raised based on the resulting I-O status
      *>   value" when checking is enabled, then "the last exception
      *>   status is set to indicate that exception condition";
      *>   otherwise nothing is raised; §2002:14.8.35.3 GR25 SET LAST
      *>   EXCEPTION TO OFF: "the last exception status is set to
      *>   indicate no exception"; §2002:15.28.2 RV1 "If the last
      *>   exception status indicates no exception, alphanumeric spaces
      *>   are returned". Every one cite.py --check OK.
      *> Not built on SIZE ERROR: with the phrase §2002:14.6.4 never sets
      *>   EC-SIZE-TRUNCATION to exist (§2002:E.15), so every such leg
      *>   prints spaces whatever the TURN does.
      *> DERIVATION. F1 and F2 are empty: every READ is at end; each
      *> READ is preceded by SET LAST EXCEPTION TO OFF and its AT END
      *> phrase shows the last exception status.
      *>   1 no TURN yet (GR1): unchecked -> spaces.
      *>   2 the ON TURN sits inside this READ, so it does not apply to
      *>     that statement (GR4) -> spaces.
      *>   3 the next READ follows the directive -> EC-I-O-AT-END.
      *>   4 SET LAST EXCEPTION TO OFF -> spaces.
      *>   5 a later READ, no OFF between: "remains enabled"
      *>     -> EC-I-O-AT-END.
      *>   6 after '>>TURN EC-I-O-AT-END CHECKING OFF' -> spaces.
      *>   7 'EC-I-O-AT-END F1 CHECKING ON': READ of the empty F1 is
      *>     raised -> F1 [EC-I-O-AT-END]; F2 is not named -> spaces.
      *> An implementation that applied the TURN to its enclosing
      *> statement shows the name on 2; one that did not enable the
      *> following statements shows spaces on 3 or 5; one that ignored
      *> file-name-1 shows the name on 7 F2.
      *> The nested-statement question (a statement inside a phrase of
      *> the statement holding the TURN) is deliberately not exercised.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TRN04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2TRN041.DAT".
           SELECT F2 ASSIGN TO "G2TRN042.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "1 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1
       >>TURN EC-I-O-AT-END CHECKING ON
             AT END
               DISPLAY "2 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "3 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
           SET LAST EXCEPTION TO OFF.
           DISPLAY "4 [" FUNCTION EXCEPTION-STATUS "]".
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "5 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
       >>TURN EC-I-O-AT-END CHECKING OFF
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "6 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
       >>TURN EC-I-O-AT-END F1 CHECKING ON
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "7 F1 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "7 F2 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1 F2.
           GOBACK.
       END PROGRAM G2TRN04.
      *>--- test
      *> id: g2tn05_with_location
      *> rules: [2002-GR-7.2.19.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.3 GR5 - "If the LOCATION phrase is specified, all
      *>   information necessary to identify a source statement for the
      *>   EXCEPTION-LOCATION, EXCEPTION-LOCATION-N, and
      *>   EXCEPTION-STATEMENT functions is made available to the run
      *>   unit." Checking for EC-OVERFLOW-STRING is ON WITH LOCATION;
      *>   the STRING overflows its 3-character receiver
      *>   (§2002:14.8.39.3 GR8b), so the condition is raised and the
      *>   last exception status set to it (§2002:14.5.12.1); ON
      *>   OVERFLOW CONTINUE handles it (GR8c).
      *> The second sentence of GR5 (LOCATION not specified) is the
      *>   implementor's choice, witnessed at 2002 by
      *>   cases/7.3.25-TURN/turn-location-unspecified.
      *> EXPECTED OUTPUT, DERIVED:
      *>   S=[EC-OVERFLOW-STRING<13 sp>]   §2002:15.28.2 RV1, 31 chars.
      *>   L-PREFIX=[G2TN05; MAIN-PARA; ]  §2002:15.25.2 RV2b: the
      *>     PROGRAM-ID name, "; ", the paragraph-name (no section), "; ".
      *>   L-LINE-ID PRESENT  RV2b part 3: an implementor-defined source
      *>     line identifier follows (its value is not pinned: the NOTE
      *>     says it is not consistent between compilations).
      *>   N-PREFIX OK / N-LINE-ID PRESENT  §2002:15.26.2 RV2, the same
      *>     parts as national characters.
      *>   T=[STRING<25 sp>]  §2002:15.27.2 RV2: the statement name in
      *>     upper case, left-justified and space-filled, read through a
      *>     31-character item (RV2's width). GR5 makes the name
      *>     available; the returned value's total width is RV2's own
      *>     row (this build returns 63 characters, a 2002 defect lead).
      *> Fails if: the location is not saved (one space, 15.25.2 RV1),
      *>   a part is missing or misordered, or the statement name wrong.
       >>TURN EC-OVERFLOW-STRING CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TN05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-DST PIC X(3).
       01 W-LOC PIC X(60).
       01 W-LOCN PIC N(60).
       01 W-STMT PIC X(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-DST
               ON OVERFLOW CONTINUE
           END-STRING
           DISPLAY "S=[" FUNCTION EXCEPTION-STATUS "]"
           MOVE FUNCTION EXCEPTION-LOCATION TO W-LOC
           DISPLAY "L-PREFIX=[" W-LOC(1:19) "]"
           IF W-LOC(20:1) NOT = SPACE
               DISPLAY "L-LINE-ID PRESENT"
           ELSE
               DISPLAY "L-LINE-ID ABSENT"
           END-IF
           MOVE FUNCTION EXCEPTION-LOCATION-N TO W-LOCN
           IF W-LOCN(1:19) = N"G2TN05; MAIN-PARA; "
               DISPLAY "N-PREFIX OK"
           ELSE
               DISPLAY "N-PREFIX BAD"
           END-IF
           IF W-LOCN(20:1) NOT = SPACE
               DISPLAY "N-LINE-ID PRESENT"
           ELSE
               DISPLAY "N-LINE-ID ABSENT"
           END-IF
           MOVE FUNCTION EXCEPTION-STATEMENT TO W-STMT
           DISPLAY "T=[" W-STMT "]"
           GOBACK.
       END PROGRAM G2TN05.
      *>--- test
      *> id: g2trn06_off_disables_following
      *> rules: [2002-GR-7.2.19.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.3 GR6 - TURN ... CHECKING OFF: checking "is
      *>   disabled for all procedure division statements and procedure
      *>   division headers that follow in the compilation group and
      *>   remains disabled until another TURN directive for
      *>   exception-name-1 with the ON phrase is encountered; if
      *>   file-name-1 is specified, checking is disabled only for
      *>   exception conditions associated with that file-name. If
      *>   specified within a statement, checking for that statement is
      *>   not turned off."
      *>   cite.py: OK  §2002:7.2.19.3 GR6
      *> Supporting: §2002:7.2.19.3 GR4 (ON enables the statements that
      *>   follow); §2002:9.1.12 (I-O status 1x -> EC-I-O-AT-END set to
      *>   exist; with an AT END phrase no USE procedure is executed);
      *>   §2002:14.8.29.3 GR21 (I-O status '10', control to the AT END
      *>   imperative); §2002:14.5.12.1 raised only when enabled, and
      *>   then "the last exception status is set to indicate that
      *>   exception condition"; §2002:14.8.35.3 GR25 SET LAST EXCEPTION
      *>   TO OFF; §2002:15.28.2 RV1 spaces for no exception. Every one
      *>   cite.py --check OK.
      *> Not built on SIZE ERROR: with the phrase §2002:14.6.4 never sets
      *>   EC-SIZE-TRUNCATION to exist (§2002:E.15), so such legs cannot
      *>   tell OFF from ON.
      *> DERIVATION. F1 and F2 are empty: every READ is at end; each
      *> READ is preceded by SET LAST EXCEPTION TO OFF and its AT END
      *> phrase shows the last exception status.
      *>   1 checking is ON from the first line (GR4); the OFF TURN sits
      *>     inside this READ, so checking for that statement is not
      *>     turned off (GR6) -> EC-I-O-AT-END.
      *>   2 the next READ follows the OFF -> spaces.
      *>   3 a later READ, no ON between: "remains disabled" -> spaces.
      *>   4 after a new >>TURN EC-I-O-AT-END CHECKING ON -> the name.
      *>   5 EC-I-O-AT-END ON for every file, then EC-I-O-AT-END F2
      *>     OFF: disabled only for F2 -> F1 [EC-I-O-AT-END], F2 spaces.
      *> An implementation that turned the enclosing statement off
      *> shows spaces on 1; one whose OFF did not reach the following
      *> statements shows the name on 2 or 3; one that let the OFF
      *> outlive the ON shows spaces on 4; one that ignored file-name-1
      *> in an OFF shows spaces on 5 F1 or the name on 5 F2.
      *> The nested-statement question (a statement inside a phrase of
      *> the statement holding the TURN) is deliberately not exercised.
       >>TURN EC-I-O-AT-END CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TRN06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2TRN061.DAT".
           SELECT F2 ASSIGN TO "G2TRN062.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1
       >>TURN EC-I-O-AT-END CHECKING OFF
             AT END
               DISPLAY "1 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "2 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "3 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
       >>TURN EC-I-O-AT-END CHECKING ON
           OPEN INPUT F1.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "4 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1.
       >>TURN EC-I-O-AT-END CHECKING ON
       >>TURN EC-I-O-AT-END F2 CHECKING OFF
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "5 F1 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "5 F2 [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1 F2.
           GOBACK.
       END PROGRAM G2TRN06.
      *>--- test
      *> id: pb5725-turn-exception-name-repeated
      *> rules: [2002-SR-7.2.19.2-3]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.2 SR3 - "No exception-name shall be specified
      *>   more than once in one TURN directive."
      *>   cite.py: OK  §2002:7.2.19.2 SR3
      *> §2014:7.3.20.2 SR3 says the same (cite.py: OK).
      *> NEGATIVE: the directive names EC-I-O twice, each time with a
      *> different file-name. The prohibition grants no form; the
      *> compiler shall refuse the directive line at 2002 and 2014.
      *> (2023 SR3 keys on the name and file combination and accepts it:
      *> 7.3.25-TURN/pb5725_turn_name_with_two_files.)
       >>TURN EC-I-O F1 EC-I-O F2 CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5725TN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5725n1.dat" ORGANIZATION SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb5725n2.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "NOT ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g2trn-sr4-file-repeated
      *> rules: [2002-SR-7.2.19.2-4]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.2 SR4 - "No file-name shall be specified more than
      *>   once for one exception condition."
      *>   cite.py: OK  §2002:7.2.19.2 SR4
      *> NEGATIVE: the directive names F1 twice after the one
      *> exception-name EC-I-O-AT-END, so F1 is specified twice for that
      *> exception condition. The prohibition grants no form; the
      *> compiler shall refuse the directive line.
       >>TURN EC-I-O-AT-END F1 F1 CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TRNS4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2TRNS41.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       M1.
           DISPLAY "NOT ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g2tn03_file_name_after_ec_i_o
      *> rules: [2002-SR-7.2.19.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.2 SR5 - "If file-name-1 is specified,
      *>   exception-name-1 shall begin with the COBOL characters
      *>   'EC-I-O'." Both directives below satisfy it: file-name F1
      *>   follows EC-I-O itself, and F1 F2 follow EC-I-O-AT-END, a name
      *>   beginning EC-I-O. The program shall compile and run; its
      *>   refused counterpart g2tn04_file_name_needs_ec_i_o writes F1
      *>   after EC-SIZE. Together they pin the prefix test: this case
      *>   fails if every file-name is refused, g2tn04 if none is.
      *> EXPECTED OUTPUT, DERIVED: COMPILED (the only DISPLAY; no file
      *>   is opened, so no EC-I-O condition can occur).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TN03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2TN03A.DAT".
           SELECT F2 ASSIGN TO "G2TN03B.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       FD F2.
       01 F2-REC PIC X(10).
       PROCEDURE DIVISION.
       >>TURN EC-I-O F1 CHECKING ON
       >>TURN EC-I-O-AT-END F1 F2 CHECKING ON
       M1.
           DISPLAY "COMPILED".
           GOBACK.
       END PROGRAM G2TN03.
      *>--- test
      *> id: g2tn04_file_name_needs_ec_i_o
      *> rules: [2002-SR-7.2.19.2-5]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.2 SR5 - "If file-name-1 is specified,
      *>   exception-name-1 shall begin with the COBOL characters
      *>   'EC-I-O'." F1 is a declared file-name (SR1: a word not
      *>   beginning 'EC-' is file-name-1), written after EC-SIZE, which
      *>   does not begin EC-I-O. The program violates SR5 and nothing
      *>   else, so it shall be refused at the >>TURN line.
      *> Its accepted counterpart is g2tn03_file_name_after_ec_i_o.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TN04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2TN04.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       PROCEDURE DIVISION.
       >>TURN EC-SIZE F1 CHECKING ON
       M1.
           DISPLAY "A".
           STOP RUN.
