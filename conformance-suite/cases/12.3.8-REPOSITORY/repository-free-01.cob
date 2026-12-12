*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2727-repository-period-missing
*> rules: [FMT-12.3.8.2]
*> portable: unverified
*>---
      *> kb/Work PB2727 - ISO 12.3.8.2 closes a REPOSITORY paragraph that holds specifiers with a
      *> separator period after the last one (5.2.1).  A paragraph with none before the DATA DIVISION
      *> header compiled clean; it is refused by name at its last specifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2727RM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PI INTRINSIC
           FUNCTION E INTRINSIC
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb2727-repository-period-per-specifier
*> rules: [FMT-12.3.8.2]
*> portable: unverified
*>---
      *> kb/Work PB2727 - ISO 12.3.8.2 prints the REPOSITORY paragraph's separator period inside the
      *> bracket around its specifiers, once, after the last one; 5.2.1 binds the punctuation a general
      *> format prints.  A period after each specifier compiled clean; it is refused by name at the
      *> inner period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2727RP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PI INTRINSIC.
           FUNCTION E INTRINSIC.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb989-call-previous-definition-argument-count
*> rules: [GR-12.3.8.4-10]
*> portable: unverified
*>---
*> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details of a program prototype come from a program definition "specified
*> previously in the same compilation group" whose externalized name is the prototype's. PB989PD is such a definition
*> (it is ABOVE the program that names it, with no program prototype in the group), so CALL PB989PD is checked against
*> its one USING formal (14.9.4.3 SR25 -> 14.8.2.1: the argument count equals the formal count, except trailing OPTIONAL
*> formals omitted). The call passes two arguments: COBOL1684. The mirror shape - the definition BELOW the program
*> - takes its details from a prototype definition ahead of both (GR10 b), pb237_program_prototype) or from the external
*> repository (c).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB989PD.
DATA DIVISION.
LINKAGE SECTION.
01 L-A PIC 9(4).
PROCEDURE DIVISION USING L-A.
P.
    GOBACK.
END PROGRAM PB989PD.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB989N2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM PB989PD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-A PIC 9(4) VALUE 1.
01 WS-B PIC 9(4) VALUE 2.
PROCEDURE DIVISION.
MAIN.
    CALL PB989PD USING WS-A WS-B.
    STOP RUN.
END PROGRAM PB989N2.
*>--- test
*> id: udf_prototype
*> rules: [GR-12.3.8.4-11, GR-13.7.4-4]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:11.5 Format 2 / §2023:10.6 / §2023:12.3.8 — a FUNCTION-ID … IS PROTOTYPE signature-only unit
      *> (LINKAGE-only data + a header-only PROCEDURE DIVISION, §2023:10.6.2 SR4) precedes the caller (SR1); the
      *> in-group DEFINITION that follows is the activation target (§2023:12.3.8.4 GR11a). Proves the IS PROTOTYPE
      *> parse, the no-body emit (the prototype registers no runtime module), and forward resolution through
      *> the REPOSITORY FUNCTION specifier. WS-N=7 ⇒ SQUARER(7)=49 ⇒ P=000049.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SQUARER IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION SQUARER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPROTO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SQUARER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 0007.
       01 WS-R PIC 9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION SQUARER(WS-N).
           DISPLAY "P=" WS-R.
           STOP RUN.
       END PROGRAM UPROTO.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SQUARER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       COMPUTE-IT.
           COMPUTE L-R = L-X * L-X.
           GOBACK.
       END FUNCTION SQUARER.
*>--- test
*> id: pb989-function-definition-follows-the-specifier
*> rules: [GR-12.3.8.4-11, SR-12.3.8.3-10]
*> portable: unverified
*>---
*> kb/Work PB989 - ISO 12.3.8.4 GR11 a): the details of a function prototype come from a function definition "specified
*> previously in the same compilation group", else from a function prototype definition in it (b), else from the
*> external repository (c). The definition PB989LATE FOLLOWS the program whose REPOSITORY names it, so it is not a);
*> no function prototype definition of that name is in the group (b), and no assembly of the external repository
*> publishes it (c): none of SR10's alternatives holds, which is REPO-1 (COBOL5962) at the specifier (kb/Work PB2103)
*> (12.3.8.3 SR10 allows the name only as a prototype in the group, a definition specified PREVIOUSLY, or a function
*> with information in the external repository). Its only defect is the order: moving the definition above the
*> program, or giving the group a prototype of it ahead of every other unit (10.6.2 SR1), makes it conforming.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB989N1.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB989LATE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-N PIC 9(4) VALUE 7.
01 WS-R PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    COMPUTE WS-R = FUNCTION PB989LATE(WS-N).
    DISPLAY WS-R.
    STOP RUN.
END PROGRAM PB989N1.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB989LATE.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC 9(4).
01 L-R PIC 9(4).
PROCEDURE DIVISION USING L-X RETURNING L-R.
P.
    COMPUTE L-R = L-X * 2.
    GOBACK.
END FUNCTION PB989LATE.
*>--- test
*> id: udf_keyword_omitted
*> rules: [GR-12.3.8.4-13]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.2.3 SR2 / §2023:12.3.8.4 GR13-GR14 — FUNCTION ALL INTRINSIC in the REPOSITORY lets the word
      *> FUNCTION be OMITTED when referencing an intrinsic (SR6: a '(' after an intrinsic-function-name is
      *> always its argument list). MAX/MIN in COMPUTE and MOD in a MOVE sending position, all without the
      *> FUNCTION keyword. MAX(12,34)=34, MIN(12,34)=12, MOD(34,10)=4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UKOMIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 0012.
       01 WS-B PIC 9(4) VALUE 0034.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = MAX(WS-A, WS-B).
           DISPLAY "MAX=" WS-R.
           COMPUTE WS-R = MIN(WS-A, WS-B).
           DISPLAY "MIN=" WS-R.
           MOVE MOD(WS-B, 10) TO WS-R.
           DISPLAY "MOD=" WS-R.
           GOBACK.
       END PROGRAM UKOMIT.
*>--- test
*> id: l1_repository_bare_intrinsic_names
*> rules: [GR-12.3.8.4-13, FMT-15.46.2, FMT-15.48.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:15.46.2 / §2023:15.48.2 general formats — the ACCEPTING arm of the one
      *> permission that lets the required word FUNCTION be left out.
      *>
      *> ⛔ A DISPATCH WITH TWO ARMS, BOTH WRITTEN DOWN. §2023:8.4.3.2.3 SR2 reads "If
      *> intrinsic-function-name-1 or the ALL phrase is specified in the REPOSITORY
      *> paragraph … the word FUNCTION may be omitted from the function-identifier;
      *> otherwise the word FUNCTION is required." Its REJECTING arm is
      *> negative/l1-integer-of-date-no-function-word and negative/l1-iofd-no-
      *> function-word (no REPOSITORY paragraph, the name written bare). This is the
      *> other arm: the ALL phrase IS specified, so the same two references are
      *> legal written bare — and must return exactly what the FUNCTION-keyword
      *> spelling of the same reference returns. Writing only the negative would
      *> pin one arm of a two-arm rule and leave the permission itself unpinned.
      *>
      *> THE VALUE IS DERIVED ONCE, FROM THE RULES, NOT COPIED FROM A RUN.
      *> §2023:15.46.4 RV1 ("The returned value is in integer date form") and §2023:15.48.4 RV1
      *> ("The returned value is the integer date form equivalent of the date
      *> represented by argument-2 when analyzed according to argument-1") both
      *> resolve through §2023:15.5.2: an integer date form value is "a positive integer
      *> that represents a number of days succeeding December 31, 1600, in the
      *> Gregorian calendar", on "a starting date of Monday, January 1, 1601", over
      *> the calendar §2023:15.5.1 names and its leap Note (÷4, except a century, except
      *> a century ÷400). 1995-02-15 is 143,950 days after 1601-01-01, so its
      *> integer date form is 143951 — the same number by both routes, which is why
      *> all four lines below carry it. "YYYYMMDD" is §2023:15.3.1.2's basic calendar
      *> date format (eight characters).
      *>
      *> ⚠ 2014, not 2002: SR2's permission arrives with the REPOSITORY FUNCTION
      *> specifier at COBOL-2002 (§2023:12.3.8), but §2023:15.48 INTEGER-OF-FORMATTED-DATE
      *> arrives at COBOL-2014, and one program that writes both bare names is the
      *> honest shape for a rule both rows cite. The permission's own edition floor
      *> is pinned separately by 2002/repository_paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1REPOBARE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A8 PIC X(8) VALUE "19950215".
       01 R7 PIC 9(7).
       PROCEDURE DIVISION.
       MAIN.
      *> §2023:15.46.2 — the word omitted, then the same reference with it written.
           COMPUTE R7 = INTEGER-OF-DATE(19950215)
           DISPLAY "BARE-IOD=" R7
           COMPUTE R7 = FUNCTION INTEGER-OF-DATE(19950215)
           DISPLAY "KW-IOD=" R7
      *> §2023:15.48.2 — the same pair for the two-argument format.
           COMPUTE R7 = INTEGER-OF-FORMATTED-DATE("YYYYMMDD" A8)
           DISPLAY "BARE-IOFD=" R7
           COMPUTE R7 = FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" A8)
           DISPLAY "KW-IOFD=" R7
           GOBACK.
       END PROGRAM L1REPOBARE.
*>--- test
*> id: pb924_sum_function_arms_beside_report
*> rules: [GR-12.3.8.4-13, SR-13.18.54.3-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> THE OTHER ARM OF ISO 13.18.54.3 SR9 (kb/Work PB924): "Within a
      *> report description entry, if the keyword SUM is preceded by the
      *> keyword FUNCTION, SUM is a reference to the SUM intrinsic
      *> function.  Otherwise, SUM refers to the report writer SUM clause."
      *> The fix makes a bare SUM's '(' an arithmetic parenthesis INSIDE
      *> the report section only; this program pins what that must not
      *> break, in a unit that HAS a report section:
      *>   - FUNCTION SUM(1 2 3) in a report SOURCE clause is the function
      *>     (SR9 first sentence): 1 + 2 + 3 = 6                 => [0006]
      *>   - in the same report, SUM (WS-K * 2) 2 is the clause: one
      *>     GENERATE, 5 * 2 = 10 plus the second addend 2 (GR9) => [0012]
      *>   - after the report section closes, the keyword-omitted SUM(4 5)
      *>     (8.4.3.2.3 SR2, SUM declared in the REPOSITORY) is again the
      *>     intrinsic: 4 + 5 = 9                           => N = 09
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB924SFA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SUM INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb924sfa.txt".
           SELECT CHK ASSIGN TO "pb924sfa.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-SF.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-K    PIC 99    VALUE 5.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  N       PIC 99    VALUE 0.
       REPORT SECTION.
       RD  R-SF CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9999 SOURCE FUNCTION SUM(1 2 3).
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9999 SUM (WS-K * 2) 2.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = SUM(4 5).
           DISPLAY "N = " N.
           OPEN OUTPUT PRT.
           INITIATE R-SF.
           GENERATE DET.
           TERMINATE R-SF.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
END PROGRAM PB924SFA.
*>--- test
*> id: pb1083_repository_all_cobol_words
*> rules: [GR-12.3.8.4-14]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
       >>COBOL-WORDS UNDEFINE "SQRT"
       >>COBOL-WORDS EQUATE "PI" WITH "MYPI"
       >>COBOL-WORDS SUBSTITUTE "E" BY "EULER"
      *> FUNCTION ALL INTRINSIC AFTER >>COBOL-WORDS (kb/Work PB1083).
      *> ISO/IEC 1989:2023 §2023:12.3.8.4 GR14: ALL is "as if each of the
      *> intrinsic-function-names defined in 8.11, Intrinsic function
      *> names, except for those that may have been undefined by the
      *> COBOL-WORDS directive, were specified"; a SUBSTITUTE literal-4
      *> is replaced in that list by its literal-5, and an EQUATE
      *> literal-2 is added to it. §2023:12.3.8.3 SR13 then forbids only the
      *> names ON the list as user-defined words. So SQRT (undefined) and
      *> E (substituted away) are legal data-names here, and MYPI / EULER
      *> are intrinsic-function-names the REPOSITORY identifies, written
      *> without the word FUNCTION (§2023:8.4.3.2.3 SR2): the approximations
      *> of pi and e (§2023:15.73, §2023:15.27). It used to refuse SQRT and E
      *> (COBOL1649) and not know MYPI or EULER (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083CW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SQRT PIC 9 VALUE 7.
       01 E PIC 9 VALUE 8.
       PROCEDURE DIVISION.
           DISPLAY "SQRT=" SQRT
           DISPLAY "E=" E
           IF MYPI > 3.14159 AND MYPI < 3.14160
               DISPLAY "MYPI IS PI"
           ELSE
               DISPLAY "MYPI WRONG"
           END-IF
           IF EULER > 2.71828 AND EULER < 2.71829
               DISPLAY "EULER IS E"
           ELSE
               DISPLAY "EULER WRONG"
           END-IF
           STOP RUN.
*>--- test
*> id: pb759-expands-parameter-count
*> rules: [GR-12.3.8.4-5]
*> portable: unverified
*>---
      *> kb/Work PB759 -- ISO 12.3.8.4 GR5: "The number of parameters in the USING phrase of the EXPANDS phrase
      *> of the class-specifier shall be the same as the number of parameters in the USING clause of the
      *> CLASS-ID paragraph of object-class-name-2."  PB759NCHOLD declares ONE formal; the specifier supplies
      *> TWO actual parameters, so no class can be created from it -> COBOL2240.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB759NCBOX.
       END CLASS PB759NCBOX.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759NCHOLD USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS PB759NCHOLD.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB759NC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB759NCBOX
           CLASS PB759NCHOLD
           CLASS PB759NCHB EXPANDS PB759NCHOLD USING PB759NCBOX PB759NCBOX.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB759NC.
*>--- test
*> id: pb1083-contained-program-intrinsic-name
*> rules: [SR-12.3.8.3-12]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:12.3.8.3 SR12 with §2023:12.3.4 GR1 (kb/Work PB1083):
      *> the program-name MOD of a CONTAINED program is a user-defined word
      *> declared within the scope of its container's REPOSITORY paragraph,
      *> which identifies the intrinsic-function-name MOD (FUNCTION MOD
      *> INTRINSIC). It used to compile and run. COBOL1649.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083CP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MOD INTRINSIC.
       PROCEDURE DIVISION.
           CALL "MOD"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOD.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM MOD.
       END PROGRAM PB1083CP.
*>--- test
*> id: pb1083-special-names-intrinsic-words
*> rules: [SR-12.3.8.3-12]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:12.3.8.3 SR12 (kb/Work PB1083):
      *> "Intrinsic-function-name-1 shall not be specified as a
      *> user-defined word within the scope of this REPOSITORY paragraph"
      *> - of ANY §2023:8.3.2.2 type: the alphabet-name PI, the class-name E
      *> and the symbolic-character ABS are user-defined words declared in
      *> the scope of FUNCTION PI E ABS INTRINSIC. The screen used to be
      *> asked only for data-, condition-, index-, file-, paragraph- and
      *> section-names, so this compiled and ran. COBOL1649.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083SN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET PI IS NATIVE
           CLASS E IS "A" THRU "Z"
           SYMBOLIC CHARACTERS ABS IS 66.
       REPOSITORY.
           FUNCTION PI E ABS INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "Q".
       PROCEDURE DIVISION.
           IF WS-X IS E DISPLAY "CLASS-E" END-IF
           STOP RUN.
