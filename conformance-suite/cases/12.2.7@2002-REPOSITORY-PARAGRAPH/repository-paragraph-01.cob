      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2sum08_sum_unprefixed_undeclared
      *> rules: [2002-GR-12.2.7.3-13]
      *>---
      *> kb/Work PB5652 - the leg below g2sum07: the same unprefixed SUM
      *> intrinsic in a SOURCE operand with NO REPOSITORY declaration.
      *> §2002:12.2.7.3 GR13 lets intrinsic-function-name-1 omit the word
      *> FUNCTION only "Within the scope of the containing environment
      *> division" whose REPOSITORY names it; COBOL-85 has no REPOSITORY and
      *> prints FUNCTION in every function-identifier (§1985:IV.4.3.8.3.2).
      *> So the entry is refused at 85 and 2002 (COBOL1543); from 2014 SR9
      *> refuses it first (COBOL7933, pb5652-report-sum-unprefixed-sr9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUM08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2sum08.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA      PIC 9(3)  VALUE 1.
       01  WB      PIC 9(3)  VALUE 10.
       01  WC      PIC 9(3)  VALUE 100.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(4) SOURCE WA + SUM(WB WC).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: g2rep01_function_all_intrinsic_2002_list
      *> rules: [2002-GR-12.2.7.3-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.7.3 GR14 - "If ALL is specified in the intrinsic
      *> format of the function-specifier, it is as if each of the
      *> intrinsic-function-names defined in 8.11, Intrinsic function
      *> names, were specified."  cite.py --check -> OK
      *> §2002:12.2.7.3 GR13 - a specified intrinsic-function-name "may be
      *> specified in a function-identifier without being preceded by the
      *> word FUNCTION"  cite.py --check -> OK
      *> §2002:12.2.7.2 SR13 forbids only "the names of the intrinsic
      *> functions" as user-defined words  cite.py --check -> OK; the
      *> list is §2002:8.11 ("The following is the list of intrinsic
      *> function names" -> cite.py OK), which has no TRIM and no
      *> SECONDS-PAST-MIDNIGHT (both added after 2002).
      *> LEGS: nine §2002:8.11 names from across the list (ABS, FACTORIAL,
      *> INTEGER-OF-DATE, MAX, ORD-MAX, REVERSE, SQRT, TEST-NUMVAL,
      *> UPPER-CASE) are called with no FUNCTION word; each fails if GR14
      *> omits that name (it is then an undefined data-name). TRIM and
      *> SECONDS-PAST-MIDNIGHT are data-names; that leg fails if the
      *> compiler applies a later edition's list under ALL at 2002.
      *> DERIVATION: ABS(-7)=7; FACTORIAL(5)=5*4*3*2*1=120; INTEGER-OF-DATE
      *> (16010101)=1 (§2002:15.36.3 RV1: days "the date represented by
      *> argument-1 succeeds December 31, 1600" -> cite.py OK); MAX(3 7 5)
      *> =7; ORD-MAX(3 9 1)=2 (§2002:15.58.3 RV1: "the position of the
      *> argument-1 having the greatest value" -> cite.py OK); REVERSE
      *> ("ABC")="CBA"; SQRT(16)=4; TEST-NUMVAL("12")=0 (§2002:15.75.3
      *> RV1: 0 "If the content of argument-1 conforms to the argument
      *> rules for the NUMVAL function" -> cite.py OK); UPPER-CASE("abc")
      *> ="ABC". N is PIC 9(5), so each integer shows as five digits.
      *> The data-names display their VALUEs "TRIM" and 123.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REP03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TRIM                    PIC X(4) VALUE "TRIM".
       01  SECONDS-PAST-MIDNIGHT   PIC 9(3) VALUE 123.
       01  N                       PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = ABS(-7).
           DISPLAY "ABS:" N.
           COMPUTE N = FACTORIAL(5).
           DISPLAY "FACTORIAL:" N.
           COMPUTE N = INTEGER-OF-DATE(16010101).
           DISPLAY "INTEGER-OF-DATE:" N.
           COMPUTE N = MAX(3 7 5).
           DISPLAY "MAX:" N.
           COMPUTE N = ORD-MAX(3 9 1).
           DISPLAY "ORD-MAX:" N.
           DISPLAY "REVERSE:" REVERSE("ABC").
           COMPUTE N = SQRT(16).
           DISPLAY "SQRT:" N.
           COMPUTE N = TEST-NUMVAL("12").
           DISPLAY "TEST-NUMVAL:" N.
           DISPLAY "UPPER-CASE:" UPPER-CASE("abc").
           DISPLAY "TRIM:" TRIM.
           DISPLAY "SECONDS-PAST-MIDNIGHT:" SECONDS-PAST-MIDNIGHT.
           GOBACK.
       END PROGRAM G2REP03.
      *>--- test
      *> id: g2rep01_all_intrinsic_later_names_are_user_words
      *> rules: [2002-SR-12.2.7.2-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.7.2 SR13 - under FUNCTION ALL INTRINSIC only "the
      *> names of the intrinsic functions" are barred as user words.
      *>   cite.py --check "§2002:12.2.7.2 SR13" "none of the names of the
      *>   intrinsic functions may be specified as a user-defined word
      *>   within the scope of this REPOSITORY paragraph" -> OK
      *>   cite.py --check "§2002:12.2.7.3 GR14" "it is as if each of the
      *>   intrinsic-function-names defined in 8.11, Intrinsic function
      *>   names, were specified" -> OK
      *> "The intrinsic functions" are the 2002 list, §2002:8.11 ("The
      *> following is the list of intrinsic function names" -> cite.py
      *> OK). TRIM and FORMATTED-DATE (added in 2014) and CONCAT (added
      *> in 2023) are not on it and are not 2002 reserved words, so in
      *> this program, whose REPOSITORY paragraph specifies FUNCTION ALL
      *> INTRINSIC, they are ordinary data-names. The refusal leg (a
      *> 2002 name, SQRT, as a data-name) is
      *> g2rep02-all-intrinsic-2002-name-as-user-word.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   NAMES - TRIM=7, FORMATTED-DATE=8, CONCAT=9, each PIC 9
      *>     => NAMES=789
      *>   UC - §2002:12.2.7 the paragraph "allows declaration of
      *>     intrinsic-function-names that may be used without specifying
      *>     the word FUNCTION" (cite.py OK); with ALL, UPPER-CASE (on
      *>     the 2002 list) is so declared, so UPPER-CASE("abc") is the
      *>     function: "ABC" => UC=ABC. This leg shows the ALL specifier
      *>     is in force, so NAMES is not admitted by ignoring it.
      *> A leg fails if a post-2002 name is refused (applying a later
      *> edition's list at 2002) or if ALL INTRINSIC is not applied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REP01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TRIM            PIC 9 VALUE 7.
       01  FORMATTED-DATE  PIC 9 VALUE 8.
       01  CONCAT          PIC 9 VALUE 9.
       01  W               PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NAMES=" TRIM FORMATTED-DATE CONCAT.
           MOVE UPPER-CASE("abc") TO W.
           DISPLAY "UC=" W.
           GOBACK.
       END PROGRAM G2REP01.
      *>--- test
      *> id: g2rep02-all-intrinsic-2002-name-as-user-word
      *> rules: [2002-SR-12.2.7.2-13]
      *> portable: unverified
      *>---
      *> §2002:12.2.7.2 SR13 - a 2002 intrinsic-function-name is refused
      *> as a user-defined word under FUNCTION ALL INTRINSIC.
      *>   cite.py --check "§2002:12.2.7.2 SR13" "none of the names of the
      *>   intrinsic functions may be specified as a user-defined word
      *>   within the scope of this REPOSITORY paragraph" -> OK
      *> SQRT is on the §2002:8.11 list; declaring it as a data-name in
      *> the scope of FUNCTION ALL INTRINSIC is the violation. The same
      *> program without the REPOSITORY paragraph is legal (SQRT is not a
      *> reserved word), so the only defect is this rule's. Expected: a
      *> diagnostic at the SQRT data description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REP02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SQRT            PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY SQRT.
           STOP RUN.
