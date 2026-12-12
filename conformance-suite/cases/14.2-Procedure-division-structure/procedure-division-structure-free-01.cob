*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1145-optional-after-by-value
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB1145 - ISO 14.2.1 prints OPTIONAL only in the BY
      *>   REFERENCE alternative of the using-phrase: after BY VALUE, the
      *>   word `OPTIONAL LY` continues the BY VALUE alternative, which has
      *>   no OPTIONAL. The threaded BY VALUE mode used to be inherited by
      *>   the plain `OPTIONAL data-name` arm and accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1145O.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC 9(3).
       01 LY PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE LX OPTIONAL LY.
           GOBACK.
*>--- test
*> id: pb1146-paragraph-after-declaratives
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB1146. ISO 14.2.1: the DECLARATIVES portion is printed only in Format 1 (with-sections), whose
      *> body after END DECLARATIVES is sections; 14.4.1: "If one paragraph is in a section, all paragraphs
      *> shall be in sections" - the declarative section ERR-S makes paragraph P1 a paragraph outside every
      *> section. Refused COBOL2797 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1146NC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1146NC.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
       P1.
           DISPLAY "B".
           STOP RUN.
*>--- test
*> id: pb1146-paragraph-before-section
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB1146. ISO 14.4.1: "If one paragraph is in a section, all paragraphs shall be in sections",
      *> and 14.2.1 Format 1 (with-sections) prints nothing between the procedure division header and the
      *> first section header - so paragraph P0 ahead of section S1 is refused COBOL2797 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1146NA.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "A".
       S1 SECTION.
       P1.
           DISPLAY "B".
           STOP RUN.
*>--- test
*> id: pb1146-second-declaratives
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB1146. ISO 14.2.1 Format 1 prints ONE bracketed DECLARATIVES ... END DECLARATIVES portion
      *> right after the procedure division header (rendered from PDF page 557: no ellipsis follows it), so a
      *> second portion is refused COBOL2797 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1146ND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1146ND.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
       DECLARATIVES.
       ERR-T SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       ERR-Q.
           DISPLAY "IN-DECLARATIVES-2".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "B".
           STOP RUN.
*>--- test
*> id: pb1146-sentence-before-section
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB1146. ISO 14.2.1 Format 1 (with-sections) prints nothing between the procedure division
      *> header and the first section header, and Format 2 (without-sections) has no section at all - so a
      *> sentence written before section S1 matches neither format and is refused COBOL2797.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1146NB.
       PROCEDURE DIVISION.
           DISPLAY "A".
       S1 SECTION.
       P1.
           DISPLAY "B".
           STOP RUN.
*>--- test
*> id: pb5987-declaratives-after-paragraph
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB5987. A DECLARATIVES portion written after a paragraph of a division without sections is out of
      *> place by the same rule (§1985:IV.6.4.1.1, §2023:14.3): COBOL2797.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5987AP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5987AP.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "B".
           STOP RUN.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
*>--- test
*> id: pb5987-declaratives-after-section
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB5987. §1985:IV.6.4.1.1: "Declarative sections must be grouped at the beginning of the Procedure
      *> Division" (§2023:14.3 the same): a DECLARATIVES portion written after a nondeclarative section is refused by
      *> that ordering rule (COBOL2797), never as a reserved word used as a user-defined word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5987AS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5987AS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "B".
           STOP RUN.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
*>--- test
*> id: pb5987-declaratives-section-then-paragraph
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB5987. A DECLARATIVES portion after a section and followed by a paragraph: COBOL2797 names the ordering
      *> rule (§1985:IV.6.4.1.1, §2023:14.3), not a parser message.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5987SP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5987SP.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "B".
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "X".
       END DECLARATIVES.
       LAST-P.
           STOP RUN.
*>--- test
*> id: pb5987-declaratives-then-paragraph
*> rules: [FMT-14.2.1]
*> portable: unverified
*>---
      *> kb/Work PB5987. A DECLARATIVES portion written after a paragraph, and followed by another paragraph (the portion is not the last unit), is out of
      *> place by the same rule (§1985:IV.6.4.1.1, §2023:14.3): COBOL2797.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5987TP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5987TP.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "B".
           STOP RUN.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
       LAST-P.
           DISPLAY "Z".
*>--- test
*> id: pb640_invoke_argument_landing_checked_2002
*> rules: [GR-14.2.3-10]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB640 - the INVOKE lane of the SAME rule. ISO 14.2.3 GR9's second branch names
      *> "a method" alongside the prototyped/NESTED program, so a BY CONTENT / BY VALUE argument
      *> to a numeric method parameter is "a COMPUTE statement without the ROUNDED phrase" into a
      *> record of the formal's description, performed by the ACTIVATING runtime element -
      *> 14.8.2.3.3 rule 2 a) says the same for conformance: "If the formal parameter is numeric,
      *> the conformance rules are the same as for a COMPUTE statement with the argument as the
      *> sending operand and the corresponding formal parameter as the receiving operand".
      *>
      *> This lane ALREADY landed caller-side, and was the second arm of the defect: the landing
      *> was unconditionally the checking-OFF one, so a magnitude the formal cannot hold - 14.7.5
      *> case 3 - stored its low-order digits with no raise even under >>TURN EC-SIZE CHECKING ON,
      *> where no-phrase rule 4 sets EC-SIZE-TRUNCATION to exist. EC-SIZE-TRUNCATION is Table 13
      *> FATAL, so 14.6.13.1.3 runs the activating element's USE declarative and the method is not
      *> entered; RESUME AT NEXT STATEMENT continues after the INVOKE.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  B1 - BIG is 10**30 into PIC S9(9)V9(9): aligned at scale 9 the result is 10**39, further
      *>    from zero than 18 digit positions permit => case 3 => EC-SIZE-TRUNCATION, and M= does
      *>    not print.
      *>  B2 - the LITERAL argument arm: 123456789012345678 aligned at scale 2 is
      *>    12345678901234567800, past the 6 digit positions of PIC S9(4)V99 => EC-SIZE-TRUNCATION.
      *>  B3 - the EXPRESSION argument arm: BIG + 0 is the same 10**30 => EC-SIZE-TRUNCATION.
      *>  B4 - the in-range control: 123.456 fits PIC S9(9)V9(9) exactly, so the method runs and
      *>    prints +000000123.456000000.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640IA02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB640IC02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB640IC02.
       01 BIG PIC 9(31) VALUE 1000000000000000000000000000000.
       01 FITS PIC S9(9)V9(9) VALUE 123.456.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB640IC02 "NEW" RETURNING OBJ
           DISPLAY "B1"
           INVOKE OBJ "WIDE" USING BY CONTENT BIG
           DISPLAY "B2"
           INVOKE OBJ "SMALL" USING BY CONTENT 123456789012345678
           DISPLAY "B3"
           INVOKE OBJ "WIDE" USING BY CONTENT (BIG + 0)
           DISPLAY "B4"
           INVOKE OBJ "WIDE" USING BY CONTENT FITS
           DISPLAY "B5"
           STOP RUN.
       END PROGRAM PB640IA02.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB640IC02 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WIDE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E1 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LW PIC S9(9)V9(9).
       PROCEDURE DIVISION USING LW.
       M1.
           MOVE LW TO E1
           DISPLAY "M=" E1.
       END METHOD WIDE.
       METHOD-ID. SMALL.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E2 PIC +9(4).99.
       LINKAGE SECTION.
       01 LS PIC S9(4)V99.
       PROCEDURE DIVISION USING LS.
       M2.
           MOVE LS TO E2
           DISPLAY "S=" E2.
       END METHOD SMALL.
       END OBJECT.
       END CLASS PB640IC02.
*>--- test
*> id: pb640_invoke_argument_landing_checked_2014
*> rules: [GR-14.2.3-10]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB640 - the INVOKE lane of the SAME rule. ISO 14.2.3 GR9's second branch names
      *> "a method" alongside the prototyped/NESTED program, so a BY CONTENT / BY VALUE argument
      *> to a numeric method parameter is "a COMPUTE statement without the ROUNDED phrase" into a
      *> record of the formal's description, performed by the ACTIVATING runtime element -
      *> 14.8.2.3.3 rule 2 a) says the same for conformance: "If the formal parameter is numeric,
      *> the conformance rules are the same as for a COMPUTE statement with the argument as the
      *> sending operand and the corresponding formal parameter as the receiving operand".
      *>
      *> This lane ALREADY landed caller-side, and was the second arm of the defect: the landing
      *> was unconditionally the checking-OFF one, so a magnitude the formal cannot hold - 14.7.5
      *> case 3 - stored its low-order digits with no raise even under >>TURN EC-SIZE CHECKING ON,
      *> where no-phrase rule 4 sets EC-SIZE-TRUNCATION to exist. EC-SIZE-TRUNCATION is Table 13
      *> FATAL, so 14.6.13.1.3 runs the activating element's USE declarative and the method is not
      *> entered; RESUME AT NEXT STATEMENT continues after the INVOKE.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  B1 - BIG is 10**30 into PIC S9(9)V9(9): aligned at scale 9 the result is 10**39, further
      *>    from zero than 18 digit positions permit => case 3 => EC-SIZE-TRUNCATION, and M= does
      *>    not print.
      *>  B2 - the LITERAL argument arm: 123456789012345678 aligned at scale 2 is
      *>    12345678901234567800, past the 6 digit positions of PIC S9(4)V99 => EC-SIZE-TRUNCATION.
      *>  B3 - the EXPRESSION argument arm: BIG + 0 is the same 10**30 => EC-SIZE-TRUNCATION.
      *>  B4 - the in-range control: 123.456 fits PIC S9(9)V9(9) exactly, so the method runs and
      *>    prints +000000123.456000000.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB640IA14.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB640IC14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB640IC14.
       01 BIG PIC 9(31) VALUE 1000000000000000000000000000000.
       01 FITS PIC S9(9)V9(9) VALUE 123.456.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB640IC14 "NEW" RETURNING OBJ
           DISPLAY "B1"
           INVOKE OBJ "WIDE" USING BY CONTENT BIG
           DISPLAY "B2"
           INVOKE OBJ "SMALL" USING BY CONTENT 123456789012345678
           DISPLAY "B3"
           INVOKE OBJ "WIDE" USING BY CONTENT (BIG + 0)
           DISPLAY "B4"
           INVOKE OBJ "WIDE" USING BY CONTENT FITS
           DISPLAY "B5"
           STOP RUN.
       END PROGRAM PB640IA14.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB640IC14 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WIDE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E1 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LW PIC S9(9)V9(9).
       PROCEDURE DIVISION USING LW.
       M1.
           MOVE LW TO E1
           DISPLAY "M=" E1.
       END METHOD WIDE.
       METHOD-ID. SMALL.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E2 PIC +9(4).99.
       LINKAGE SECTION.
       01 LS PIC S9(4)V99.
       PROCEDURE DIVISION USING LS.
       M2.
           MOVE LS TO E2
           DISPLAY "S=" E2.
       END METHOD SMALL.
       END OBJECT.
       END CLASS PB640IC14.
*>--- test
*> id: pb873_by_value_image_carried_formal
*> rules: [GR-14.2.3-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB873 - the GR9/GR10 COMPUTE arm of the same crossing: a
      *> NESTED activation, whose formal description the activating
      *> element knows, into an IMAGE-CARRIED (redefined) numeric formal.
      *> ISO 14.2.3 GR10: "The allocated record is a data item of the same
      *> description as the formal parameter" and the argument is its
      *> sending operand in "a COMPUTE statement without the ROUNDED
      *> phrase"; GR9's NESTED branch performs the same COMPUTE for BY
      *> CONTENT. The record's description is S9(4)V99 - SIGNED - so the
      *> image the callee sees carries the operational sign.
      *> Sign characters: the IBM trailing over-punch (DOC-A.1-177):
      *> -4 = "M", -0 = "}".
      *> Derived:
      *>   BY VALUE SM (-12.34)       -> 00123M, negative
      *>   BY VALUE -7                -> -7.00  = 00070}, negative
      *>   BY VALUE SX (-123.4)       -> -123.40 = 01234}, negative
      *>   BY CONTENT -45.5           -> -45.50 = 00455}, negative
      *>   BY CONTENT SM              -> 00123M; the callee's SUBTRACT
      *>     reaches only the allocated record, so SM stays -12.34.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB873MAIN02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SM  PIC S9(4)V99 VALUE -12.34.
       01 SX  PIC S9(6)V9 VALUE -123.4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB873VAL02" AS NESTED USING BY VALUE SM
           CALL "PB873VAL02" AS NESTED USING BY VALUE -7
           CALL "PB873VAL02" AS NESTED USING BY VALUE SX
           CALL "PB873CNT02" AS NESTED USING BY CONTENT -45.5
           CALL "PB873CNT02" AS NESTED USING BY CONTENT SM
           DISPLAY "SM-AFTER " SM
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB873VAL02.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV  PIC S9(4)V99.
       01 LVX REDEFINES LV PIC X(6).
       PROCEDURE DIVISION USING BY VALUE LV.
       VAL-PARA.
           IF LV < 0
               DISPLAY "VALUE [" LVX "] NEGATIVE"
           ELSE
               DISPLAY "VALUE [" LVX "] NOT-NEGATIVE"
           END-IF
           GOBACK.
       END PROGRAM PB873VAL02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB873CNT02.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN  PIC S9(4)V99.
       01 LNX REDEFINES LN PIC X(6).
       PROCEDURE DIVISION USING LN.
       CNT-PARA.
           IF LN < 0
               DISPLAY "CONTENT [" LNX "] NEGATIVE"
           ELSE
               DISPLAY "CONTENT [" LNX "] NOT-NEGATIVE"
           END-IF
           SUBTRACT 1 FROM LN
           GOBACK.
       END PROGRAM PB873CNT02.
       END PROGRAM PB873MAIN02.
