*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb66-value-form-float-edited
*> rules: [SR-13.18.63.3-6]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.18.63.3 SR6: "literals for floating-point formats shall be specified as floating-point,
      *> though the figurative constant ZERO or ZEROES and the integer and decimal forms of the literal zero may
      *> also be specified" - a NONZERO fixed-point literal on a floating-point numeric-edited item is
      *> COBOL1659 (kb/Work PB66); the level-88 (format 2) form of the VALUE clause is under the same rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB66NVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC -9.9(5)E+99 VALUE 12.5.
       01 E2 PIC +9.99E+99.
          88 E2-BIG VALUE 100.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb921-condition-name-numeric-edited-below-2023
*> rules: [SR-13.18.63.3-6]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR6 - "If the item is of category numeric-edited, then, subject to Syntax rules 2 and 3,
      *> literals in formats 1, 2, and 4 of the VALUE clause may be numeric when they shall be converted to their
      *> numeric-edited forms according to the rules for the MOVE statement" - is the ONLY rule that admits a
      *> numeric literal on a numeric-edited subject, and Annex E.3.3 item 43 DATES it: "VALUE clause,
      *> numeric-edited items and numeric literals. It is now permitted to allow numeric-edited data items to be
      *> assigned values specified as numeric literals." A COBOL-2023 addition, so below 2023 the edited image had
      *> to be written as an alphanumeric or national literal (SR7).
      *>
      *> THIS IS THE FORMAT-3 (condition-name) SPELLING OF THAT SAME FACT, and it is the gating negative that
      *> conformance-suite/cases/13.18.63-VALUE/pb560_condition_value_numeric_edited_2023 never had: PB560's own gating negative
      *> writes the FORMAT-1 spelling (`01 WS-A PIC ZZ9.99 VALUE 10.`), so it was green while the construct its
      *> positive actually rides was ungated. MEASURED BEFORE (kb/Work PB921): at --std 85 this program compiled
      *> clean, ran, and stored the COBOL-2023 edited image ` 10.00` - a COBOL-85 compiler has no such conversion,
      *> so a program relying on it is not COBOL-85 source, and `--std 85` said it was.
      *>
      *> 13.18.63.4 GR19 ("The characteristics of a condition-name are implicitly those of its conditional
      *> variable") and 14.9.39.4 GR6 (`SET condition-name TO TRUE` places the literal "according to the rules for
      *> the VALUE clause") are why format 3 rides SR6's conversion, hence SR6's edition; the determination and
      *> the strict-reading counter-argument are recorded on kb/Work PB921.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB921CONDNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC ZZ9.99.
          88 A-TEN VALUE 10.
       PROCEDURE DIVISION.
       MAIN.
           SET A-TEN TO TRUE
           DISPLAY "A=[" WS-A "]"
           STOP RUN.
*>--- test
*> id: pb921-report-numeric-edited-below-2023
*> rules: [SR-13.18.63.3-6]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR6 NAMES FORMAT 4 - "literals in formats 1, 2, and 4 of the VALUE clause may be numeric"
      *> - so a report-section printable item's numeric literal rides exactly the same COBOL-2023 introduction
      *> (Annex E.3.3 item 43) as its format-1 and format-2 siblings. It did not: a report entry's VALUE operands
      *> never passed through the data-division literal funnel, so this program compiled clean at --std 85 and
      *> PRINTED the COBOL-2023 edited image ` 10.00`, while `01 X PIC ZZ9.99 VALUE 10.` was refused there
      *> (kb/Work PB921 - the third arm of the one dispatch; the other two are format 1, already gated, and
      *> format 3, whose gating negative is pb921-condition-name-numeric-edited-below-2023).
      *>
      *> The report-writer vehicle itself is available at every edition this case is rejected at: a single-operand
      *> COLUMN with a LINE clause needs none of the COBOL-2002 multiple-COLUMN / COLUMNS-ARE spellings, so the
      *> only thing that refuses this program below 2023 is the rule under test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB921RPTNE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb921rptne.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-NE.
       WORKING-STORAGE SECTION.
       01  WS-DONE PIC X VALUE "N".
       REPORT SECTION.
       RD  R-NE PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC ZZ9.99 VALUE 10.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-NE.
           GENERATE DET.
           TERMINATE R-NE.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
*>--- test
*> id: pb921_numeric_edited_value_formats
*> rules: [SR-13.18.63.3-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB921 - the OVER-REJECTION GUARD for the one ISO 13.18.63.3 SR6 edition screen, at the edition
      *> that introduced the rule. SR6 - "If the item is of category numeric-edited, then, subject to Syntax rules
      *> 2 and 3, literals in formats 1, 2, and 4 of the VALUE clause may be numeric when they shall be converted
      *> to their numeric-edited forms according to the rules for the MOVE statement" - is dated by Annex E.3.3
      *> item 43 ("It is now permitted to allow numeric-edited data items to be assigned values specified as
      *> numeric literals"), a COBOL-2023 addition. The screen that enforces that edition used to be written at
      *> ONE call site and so reached only formats 1 and 2; it is now asked once, from the funnel every format's
      *> literal passes through. This program is what proves the wider reach did not become a wider REJECTION:
      *> every arm below is legal at COBOL-2023 and shall compile and produce its computed value. The gating
      *> negatives are conformance-suite/cases/13.18.63-VALUE/pb921-condition-name-numeric-edited-below-2023 (format 3) and
      *> pb921-report-numeric-edited-below-2023 (format 4).
      *>
      *> EXPECTED VALUES, COMPUTED FROM THE RULES - never measured:
      *>   A  format 3 over PIC ZZ9.99. 14.9.39.4 GR6 places the literal "according to the rules for the VALUE
      *>      clause", i.e. SR6's MOVE-rules conversion. 13.18.40.5 editing rule 7 a) puts the replacement
      *>      character (a space, for 'Z') in "any character position immediately preceding ... the first nonzero
      *>      numeric character in the item": the integer positions ZZ9 hold 010, so Z->space, Z->'1', 9->'0',
      *>      and the fraction is 00. A = [ 10.00]. 8.8.4.5.3 then makes A-TEN true right after the SET.
      *>   B  format 3 with the ALPHANUMERIC edited image instead - SR7's spelling, legal at EVERY edition and
      *>      untouched by the edition screen (the screen asks about a NUMERIC literal only). B = [ 10.00].
      *>   C  format 3 with the literal zero. It is a numeric literal like any other (kb/Work PB3566: SR6's last
      *>      sentence, "the integer and decimal forms of the literal zero may also be specified for either
      *>      format", exempts nothing below 2023, see pb3566-numeric-edited-value-zero-below-2023), so it is
      *>      legal here at 2023. PIC ZZ9 holding 0 suppresses both leading zeros and prints the 9 position:
      *>      C = [  0].
      *>   D  format 4 (report-section) over PIC ZZ9.99, the same conversion into a printable item, read back
      *>      through a LINE SEQUENTIAL view of the report file: D = [ 10.00].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB921-NE-VALUE-FORMATS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb921nevf.txt".
           SELECT CHK ASSIGN TO "pb921nevf.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-NE.
       FD  CHK.
       01  CHK-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-A PIC ZZ9.99.
          88 A-TEN VALUE 10.
       01  WS-B PIC ZZ9.99.
          88 B-TEN VALUE " 10.00".
       01  WS-C PIC ZZ9.
          88 C-ZERO VALUE 0.
       REPORT SECTION.
       RD  R-NE PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC ZZ9.99 VALUE 10.
       PROCEDURE DIVISION.
       MAIN.
           SET A-TEN TO TRUE
           DISPLAY "A=[" WS-A "]"
           IF A-TEN DISPLAY "A-TRUE" ELSE DISPLAY "A-FALSE" END-IF
           SET B-TEN TO TRUE
           DISPLAY "B=[" WS-B "]"
           IF B-TEN DISPLAY "B-TRUE" ELSE DISPLAY "B-FALSE" END-IF
           SET C-ZERO TO TRUE
           DISPLAY "C=[" WS-C "]"
           IF C-ZERO DISPLAY "C-TRUE" ELSE DISPLAY "C-FALSE" END-IF
           OPEN OUTPUT PRT
           INITIATE R-NE
           GENERATE DET
           TERMINATE R-NE
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM SHOW-LINE
               END-READ
           END-PERFORM
           CLOSE CHK
           GOBACK.
       SHOW-LINE.
           IF CHK-REC NOT = SPACES
               DISPLAY "D=[" CHK-REC(1:6) "]"
           END-IF.
END PROGRAM PB921-NE-VALUE-FORMATS.
*>--- test
*> id: pb97-value-form-fixed-edited
*> rules: [SR-13.18.63.3-6]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.18.63.3 SR6: "literals for fixed-point formats shall be specified as fixed-point" - a
      *> floating-point literal (8.3.3.3.3) on a FIXED-POINT numeric-edited item is COBOL1659, and a
      *> floating-point ZERO (0.0E+0) is not among the zero forms SR6 admits for either format (the figurative
      *> ZERO and the integer / decimal literal zero are). kb/Work PB97; the same rule reaches the level-88 form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB97NVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE1 PIC ZZ9.99 VALUE 1.5E+2.
       01 NE2 PIC ZZ9.99 VALUE 0.0E+0.
       01 NE3 PIC ZZ9.99.
          88 NE3-BIG VALUE 1.5E+2.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb560-numeric-edited-value-below-2023
*> rules: [SR-13.18.63.3-6, GR-13.18.63.4-19]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR6 - "If the item is of category numeric-edited, then, subject to Syntax rules
*> 2 and 3, literals in formats 1, 2, and 4 of the VALUE clause may be numeric when they shall be converted
*> to their numeric-edited forms according to the rules for the MOVE statement". Annex E.3.3 item 43 dates
*> that permission: "VALUE clause, numeric-edited items and numeric literals. It is now permitted to allow
*> numeric-edited data items to be assigned values specified as numeric literals" - a COBOL-2023 addition,
*> so below 2023 the version-conformance pass rejects it (COBOL0900).
*> This is the gating negative of conformance-suite/cases/13.18.63-VALUE/pb560_condition_value_numeric_edited_2023, whose
*> legs all rest on that conversion; it pins the edition band the positive runs in.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB560NEVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-A PIC ZZ9.99 VALUE 10.
PROCEDURE DIVISION.
MAIN.
    DISPLAY WS-A
    STOP RUN.
*>--- test
*> id: pb560_condition_value_numeric_edited_2023
*> rules: [SR-13.18.63.3-6, GR-13.18.63.4-19, GR-14.9.39.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB560 - the NUMERIC-EDITED legs of the ONE level-88 VALUE recipe. IN THE 2023 CORPUS because a
      *> numeric-literal VALUE for a numeric-edited item is itself a COBOL-2023 introduction (Annex E.3.3 item
      *> 43, "It is now permitted to allow numeric-edited data items to be assigned values specified as numeric
      *> literals"; the gating negative is conformance-suite/cases/13.18.63-VALUE/pb560-numeric-edited-value-below-2023).
      *>
      *> ISO 14.9.39.4 GR6: the literal "is placed in the conditional variable according to the rules for the
      *> VALUE clause"; 13.18.63.4 GR19: "The characteristics of a condition-name are implicitly those of its
      *> conditional variable"; 8.8.4.5.3 GR3 makes the test true exactly when the stored value is one of the
      *> condition's values. So SET <cond> TO TRUE followed by IF <cond> is an IDENTITY, and every pair below
      *> measures it. The SET emitter used to carry its own literal recipe, which stored the raw literal TEXT
      *> where the VALUE clause composes an EDITED IMAGE - so each of these stored a wrong value AND left its
      *> own condition false.
      *>
      *> The expected images are COMPUTED FROM THE RULES, not measured:
      *>   A  13.18.63.3 SR6 - a numeric literal for a numeric-edited item is "converted to their
      *>      numeric-edited forms according to the rules for the MOVE statement". 10 into PIC ZZ9.99:
      *>      13.18.40.5 editing rule 7 a) puts the replacement character (a space, for 'Z') in "any character
      *>      position immediately preceding ... the first nonzero numeric character in the item", so the first
      *>      Z is a space, the second carries the 1, the 9 carries the 0, and the fraction is 00 - " 10.00".
      *>      MEASURED BEFORE: [10    ], and A-TEN was FALSE right after the SET.
      *>   B  13.18.63.3 SR8 NOTE 2 - "When the BLANK WHEN ZERO clause appears in the data description entry
      *>      of a numeric-edited item and the VALUE clause is a numeric literal, including the figurative
      *>      constant ZERO, then the BLANK WHEN ZERO clause does effect initialization." So 0 into
      *>      PIC ZZ9 BLANK WHEN ZERO is three spaces, not "0  ". MEASURED BEFORE: [0  ], B-ZERO FALSE.
      *>   C  the same SR6 conversion carrying a simple insertion character: 1234 into PIC 9,999 is "1,234".
      *>      MEASURED BEFORE: [1234 ], C-1234 FALSE.
      *>   D  a PICTURE format-2 (LOCALE) numeric-edited variable has NO compile-time image at all - 13.18.40.5
      *>      editing rule 11 ("When locale-name-1 is specified, the locale used in editing and de-editing the
      *>      item is the one associated with that name ...; otherwise, the current locale is used") - so its value
      *>      is composed at RUN TIME through the one locale composer, exactly as its own VALUE clause and its
      *>      condition test already were. Hand-derived (en-US): 10 into $Z9.99 SIZE 8 is "  $10.00".
      *>      MEASURED BEFORE: the raw text [10      ], D-TEN FALSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB560-COND-VALUE-2023.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC ZZ9.99.
          88 A-TEN VALUE 10.
       01 WS-B PIC ZZ9 BLANK WHEN ZERO.
          88 B-ZERO VALUE 0.
       01 WS-C PIC 9,999.
          88 C-1234 VALUE 1234.
       01 WS-D PIC $Z9.99 LOCALE IS US SIZE IS 8.
          88 D-TEN VALUE 10.
       PROCEDURE DIVISION.
           SET A-TEN TO TRUE
           DISPLAY "A=[" WS-A "]"
           IF A-TEN DISPLAY "A-TRUE" ELSE DISPLAY "A-FALSE" END-IF
           SET B-ZERO TO TRUE
           DISPLAY "B=[" WS-B "]"
           IF B-ZERO DISPLAY "B-TRUE" ELSE DISPLAY "B-FALSE" END-IF
           SET C-1234 TO TRUE
           DISPLAY "C=[" WS-C "]"
           IF C-1234 DISPLAY "C-TRUE" ELSE DISPLAY "C-FALSE" END-IF
           SET D-TEN TO TRUE
           DISPLAY "D=[" WS-D "]"
           IF D-TEN DISPLAY "D-TRUE" ELSE DISPLAY "D-FALSE" END-IF
           GOBACK.
END PROGRAM PB560-COND-VALUE-2023.
*>--- test
*> id: pb1722-table-value-overwritten-literal-class
*> rules: [SR-13.18.63.3-7]
*> portable: unverified
*>---
      *> EVERY LITERAL A FORMAT 2 VALUE CLAUSE WRITES IS SCREENED, EVEN ONE A
      *> LATER PHRASE OVERWRITES (kb/Work PB1722). ISO/IEC 1989:2023
      *> 13.18.63.3 SR7: "If the item is of category numeric-edited and the
      *> literal is of class alphanumeric or national, the class of the
      *> literal shall conform to that of the data item". N"12" is national
      *> and NE is a usage-DISPLAY numeric-edited item, so the clause is
      *> non-conforming whatever GR15 later assigns to occurrence 1. The
      *> screen used to read the resolved element map, where the second
      *> phrase had replaced N"12", so the program compiled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1722NE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NE-G.
           05  NE PIC ZZ9 OCCURS 3 VALUE N"12" FROM (1) TO (1)
                                         "5" FROM (1) TO (1).
       PROCEDURE DIVISION.
           DISPLAY NE (1).
           STOP RUN.
*>--- test
*> id: pb4678-typedef-group-member-condition-class
*> rules: [SR-13.18.63.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR7 over the two other places a type declaration holds a VALUE literal.  13.18.58.4 GR1:
      *> "Subordinate data description entries, condition-name entries, and RENAMES clauses are part of the type
      *> declaration of that type."  GR3: all other clauses are assumed by data defined using the type-name.  The
      *> group's USAGE NATIONAL is inherited by its members (13.18.60.4 GR1), so the numeric-edited member M is of
      *> class national (8.5.2.1 Table 2), and the alphanumeric literal "ABC" of its condition-name M-OK does not
      *> conform.  The member's own N"12" does, and is accepted.  Nothing references GT: the compiler answered
      *> SR7 only at a TYPE user, so a condition-name of an unused declaration was never asked (kb/Work PB4678).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4678G1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT TYPEDEF USAGE NATIONAL.
          05 M PIC ZZ9 VALUE N" 12".
             88 M-OK VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb4678-typedef-unused-value-class
*> rules: [SR-13.18.63.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR7: "If the item is of category numeric-edited and the literal is of class alphanumeric or
      *> national, the class of the literal shall conform to that of the data item".  8.5.2.1 Table 2 makes a
      *> numeric-edited item of usage national of class national, so the alphanumeric literal "ABC" does not
      *> conform.  The entry is a type declaration (13.18.58.4 GR1) that no item references: the rule is a
      *> property of the declaration, and the compiler answered it only at a TYPE user (kb/Work PB4678).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4678C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NT TYPEDEF PIC ZZ9 USAGE NATIONAL VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb646-national-numeric-edited-value-class
*> rules: [SR-13.18.63.3-7]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR7 - "If the item is of category numeric-edited and the literal is of
*> class alphanumeric or national, the class of the literal shall conform to that of the data item".
*> 8.5.2.1 Table 2 puts "Numeric-edited (if usage is national)" in class NATIONAL, so a usage-NATIONAL
*> numeric-edited item takes a NATIONAL literal and this ALPHANUMERIC one does not conform: COBOL0898.
*> The conforming spelling is conformance:cases/13.18.40-PICTURE/pb646_national_form_numeric_2023's NED (VALUE N"  7").
*> The opposite direction is conformance:cases/13.18.63-VALUE/pb646-numeric-edited-value-national-class.
*> The SECOND entry is the 13.18.60.4 GR1 group-inherited spelling of the same defect: the verdict is
*> the resolved usage's, so it is refused identically (kb/Work PB646).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB646VC1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-NE PIC ZZ9 USAGE NATIONAL VALUE "  1".
01 W-GG USAGE NATIONAL.
   05 W-GE PIC ZZ9 VALUE "  1".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb646-numeric-edited-value-national-class
*> rules: [SR-13.18.63.3-7]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR7, the OTHER direction - 8.5.2.1 Table 2 puts "Numeric-edited (if usage
*> is display)" in class ALPHANUMERIC, so a usage-DISPLAY numeric-edited item takes an ALPHANUMERIC
*> literal and this NATIONAL one does not conform: COBOL0898. SR7 bites both ways, and neither way
*> was observable while 13.18.60.3 SR12's national-form numeric-edited item was staged loud at
*> COBOL0899 - the class of a numeric-edited item could only ever be alphanumeric (kb/Work PB646).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB646VC2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-DE PIC ZZ9 VALUE N"  1".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
