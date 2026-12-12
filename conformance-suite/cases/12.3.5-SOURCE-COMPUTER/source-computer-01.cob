      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3373-source-computer-literal-clause
      *> rules: [FMT-12.3.5.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3373 - the CLOSED ISO 12.3.5.2 general format, SOURCE-COMPUTER. [computer-name-1] .
      *> A literal is not in it.  Written after the computer-name, the literal used to leave the
      *> parser ONE reading: the name-less paragraph (12.3.5.3 SR1 lets its second period go) and
      *> then an unrecognized configuration paragraph XYZ "LIT", so XYZ was refused as a paragraph of
      *> the CONFIGURATION SECTION (COBOL1971; at 85 also as an area-A header, COBOL3734).  The
      *> literal is now refused BY NAME in the SOURCE-COMPUTER paragraph's format (COBOL1970), the
      *> one diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3373SL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ "LIT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3373SL".
           STOP RUN.
      *>--- test
      *> id: pb3373-source-computer-signed-literal-clause
      *> rules: [FMT-12.3.5.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3373 - the CLOSED ISO 12.3.5.2 general format "SOURCE-COMPUTER. [ computer-name-1 ] ."
      *> holds no literal, and a SIGN-LED numeric literal is a literal like any other (ISO 8.3.3.3.2 2):
      *> "If a sign is used, it shall appear as the leftmost character of the literal").  Outside the
      *> list and argument regions -1 is two tokens, MINUS and INTEGERLIT, and the error production's run
      *> could not open at the sign, so the literal drew a bare parse error ("COBOL0001: unexpected '-'")
      *> naming no format.  The run now opens at a sign-led numeric literal as it opens at a one-token
      *> literal: XYZ is the computer-name and -1 is refused BY NAME in the SOURCE-COMPUTER paragraph's
      *> format (COBOL1970), quoted whole, the one diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3373SS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ -1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3373SS".
           STOP RUN.
      *>--- test
      *> id: pb3390-source-computer-comma-decimal-clause
      *> rules: [FMT-12.3.5.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3390 - the CLOSED ISO 12.3.5.2 general format prints SOURCE-COMPUTER.
      *> [ computer-name-1 ] . and nothing else. Under DECIMAL-POINT IS COMMA, ,5 is ONE numeric
      *> literal (a comma that no space follows is no separator, ISO 8.3.5 2)), and the error
      *> production did not open at it, so XYZ was refused as an unrecognized configuration
      *> paragraph. It opens at it now: XYZ is the computer-name and ,5 is refused BY NAME in the
      *> SOURCE-COMPUTER paragraph's format (COBOL1970), quoted whole, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3390SC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ ,5.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3390SC".
           STOP RUN.
      *>--- test
      *> id: pb5920-source-computer-literal-name
      *> rules: [FMT-12.3.5.2, 1985-SR-VI.4.3.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5920 - a computer-name is a system-name, which is a COBOL word, so a literal written in its place
      *> is refused (§1985:VI.4.3.3 SR1 "Computer-name is a system-name."; §2002:8.3.1.1.2, §2014:8.3.1.1.2 and
      *> §2023:8.3.2.3.1 give the formation of every system-name as a COBOL word's with the implementor's restrictions).
      *> The SOURCE-COMPUTER paragraph ends at its period when no name follows, so the grammar meets the literal as
      *> the next CONFIGURATION SECTION paragraph, and the refusal used to say the literal was "not a paragraph of the
      *> CONFIGURATION SECTION" (COBOL1971). It now says what was written: the paragraph's computer-name-1 is no
      *> system-name (COBOL7654), at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5920SL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB5920SL".
           STOP RUN.
      *>--- test
      *> id: pb6011-source-computer-reserved-word-name
      *> rules: [FMT-12.3.5.2, 1985-SR-VI.4.3.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6011, PB5985 - SOURCE-COMPUTER. MERGE. writes a reserved word where
      *> computer-name-1 stands (§1985:VI.4.3.3 SR1; §1985:III.2). The paragraph ends at its
      *> period when no name follows, so the parse layer met MERGE as the next CONFIGURATION
      *> SECTION paragraph (COBOL1971); it is now COBOL7654, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6011SC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. MERGE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: pb5795_computer_name_spelled_as_device_name
      *> rules: [FMT-12.3.5.2, FMT-12.3.6.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5795, the later editions. §2023:8.3.2.3.1: "Within
      *> an implementation, a given system-name shall not belong to more
      *> than one of the following types of system-names: device-name,
      *> feature-name, and switch-name." (§2002:8.3.1.1.2 alike).
      *> Computer-name is not among them, so a computer-name spelled as
      *> this implementation's device-name CONSOLE (DOC-A.1-198) is
      *> legal, beside SPECIAL-NAMES using CONSOLE as the device-name it
      *> is. At COBOL-85 the three types of system-name are disjoint and
      *> the same program is refused
      *> (pb5795-computer-name-is-implementor-name-85).
      *> A leg fails if either paragraph is refused, or if the DISPLAY
      *> UPON the mnemonic-name does not print RAN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5795A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. CONSOLE.
       OBJECT-COMPUTER. CONSOLE.
       SPECIAL-NAMES. CONSOLE IS MYCON.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN" UPON MYCON.
           GOBACK.
       END PROGRAM PB5795A.
      *>--- test
      *> id: pb5884_computer_name_spelled_as_assign_name
      *> rules: [FMT-12.3.5.2, FMT-12.3.6.2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5884, the later edition. §2023:8.3.2.3.1: "Within
      *> an implementation, a given system-name shall not belong to more
      *> than one of the following types of system-names: device-name,
      *> feature-name, and switch-name." Computer-name is not among
      *> them, so a computer-name spelled as this implementation's ASSIGN
      *> device class DISK (DOC-A.1-71) or its RECORD DELIMITER name
      *> LINE-SEQUENTIAL (DOC-A.1-150) is legal, beside a file control
      *> entry that uses both as the implementor-names they are. At
      *> COBOL-85 the three types of system-name are disjoint and the
      *> same program is refused
      *> (pb5884-computer-name-is-assign-or-delimiter-name-85).
      *> A leg fails if either paragraph is refused, or if the DISPLAY
      *> does not print RAN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5884A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. DISK.
       OBJECT-COMPUTER. LINE-SEQUENTIAL.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO DISK "pb5884a.dat"
               RECORD DELIMITER IS LINE-SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(5).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN".
           GOBACK.
       END PROGRAM PB5884A.
      *>--- test
      *> id: pb830_computer_paragraph_clauses_85
      *> rules: [FMT-12.3.5.2, FMT-12.3.6.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB830 - the X3.23-1985 SOURCE-COMPUTER and OBJECT-COMPUTER paragraphs, written in the
      *> '85 format's own printed order:
      *>   SOURCE-COMPUTER. computer-name [WITH DEBUGGING MODE].
      *>   OBJECT-COMPUTER. computer-name [MEMORY SIZE integer {WORDS|CHARACTERS|MODULES}]
      *>       [PROGRAM COLLATING SEQUENCE IS alphabet-name] [SEGMENT-LIMIT IS segment-number].
      *> The three '85 clauses ISO 2002 deleted (VCR rows 7.7-7.9) used to be a `~DOT` token SINK behind
      *> the computer-name, which ran to the period: it swallowed arbitrary words at every edition AND
      *> left no place for SEGMENT-LIMIT after PROGRAM COLLATING SEQUENCE, so this LEGAL '85 program was
      *> rejected with COBOL0001.  The clauses are now modelled rules, and the collating sequence named
      *> here must still take effect: under the descending alphabet AL-REV, "A" is HIGHER than "Z"
      *> (PROGRAM COLLATING SEQUENCE governs nonnumeric comparison), so the IF prints REVERSED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB830C85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. GENERIC-BOX WITH DEBUGGING MODE.
       OBJECT-COMPUTER. GENERIC-BOX
           MEMORY SIZE 8000 WORDS
           PROGRAM COLLATING SEQUENCE IS AL-REV
           SEGMENT-LIMIT IS 20.
       SPECIAL-NAMES.
           ALPHABET AL-REV IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LO PIC X VALUE "A".
       01 HI PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF LO > HI
               DISPLAY "PB830C85 REVERSED"
           ELSE
               DISPLAY "PB830C85 NATIVE"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB830C85.
      *>--- test
      *> id: pb3370_computer_paragraph_second_period
      *> rules: [FMT-12.3.5.2, SR-12.3.5.3-1, FMT-12.3.6.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB3370 - ISO 12.3.5.3 SR1: "If computer-name-1 is not specified, the second period in
      *> the General format may be omitted."  The grammar now superset-parses that second period in
      *> both computer paragraphs (so the optional computer-name's prediction commits to the paragraph
      *> and a reserved word after it is named in the paragraph's own format) and ClosedFormatPass
      *> requires it back wherever a name or a clause is written.  This LEGAL program uses both
      *> spellings: a SOURCE-COMPUTER paragraph with no name and no second period, then an
      *> OBJECT-COMPUTER paragraph with a name, a clause and its period.  The clause must still take
      *> effect: under the descending alphabet AL-REV "A" is HIGHER than "Z" (the PROGRAM COLLATING
      *> SEQUENCE governs alphanumeric comparison), so the IF prints REVERSED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3370PS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       OBJECT-COMPUTER. GENERIC-BOX
           PROGRAM COLLATING SEQUENCE IS AL-REV.
       SPECIAL-NAMES.
           ALPHABET AL-REV IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X VALUE "A".
       01 W-Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-A > W-Z
               DISPLAY "P3370PS REVERSED"
           ELSE
               DISPLAY "P3370PS NATIVE"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM P3370PS.
      *>--- test
      *> id: pb1088_dbg_contained
      *> rules: [GR-12.3.5.4-1, 1985-GR-VI.4.3.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB1088 — a contained program inherits its container's SOURCE-COMPUTER ... WITH DEBUGGING MODE.
      *> ISO/IEC 1989:2023 §2023:12.3.5.4 GR1: "All clauses of the SOURCE-COMPUTER paragraph apply to the source unit in
      *> which they are explicitly or implicitly specified and to any source unit contained within that source
      *> unit", and §2023:12.3.3 SR1 forbids the contained program its own configuration section, so inheritance is the
      *> clause's only route into it (the X3.23-1985 debug module carries the same containment rule).
      *> With the switch inherited, the contained program's USE FOR DEBUGGING section is COMPILED (not comment
      *> lines); the object-time switch is ON (the wavef_dbg_proc posture), so the declarative runs before the
      *> contained program's first nondeclarative procedure. Hand-derived stdout:
      *>   OUTER                                  (the container, before the CALL)
      *>   N=MAIN ... C=START PROGRAM             (first execution of the contained program's first nondeclarative procedure, the section)
      *>   N=P-IN ... C=START PROGRAM             (its first paragraph, entered with it; ALL PROCEDURES covers both, general rule 4)
      *>   INNER                                  (P-IN's own DISPLAY)
      *> Before the fix the contained unit reset the switch to its own (absent) clause: OUTER / INNER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1088-OUTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P-OUT.
           DISPLAY "OUTER".
           CALL "PB1088-INNER".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1088-INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM   PIC X(30).
       01 CONT PIC X(13).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES.
       DBG-BODY.
           MOVE DEBUG-NAME     TO NM.
           MOVE DEBUG-CONTENTS TO CONT.
           DISPLAY "N=" NM "C=" CONT.
       END DECLARATIVES.
       MAIN SECTION.
       P-IN.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM PB1088-INNER.
       END PROGRAM PB1088-OUTER.
      *>--- test
      *> id: pb5170-lone-second-period-at-85
      *> rules: [SR-12.3.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5170 - the edition half of pb5170_lone_second_period_2002. §1985:VI.4.3.2 prints the header and its
      *> period, then one bracket that holds computer-name and the second period, so the second period comes only with
      *> the name; §1985:IV.4.2.1 SR3 allows a period only at a sentence's end "or as shown in formats".
      *> Expected: COBOL0900 at 85, at the second period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5170NLP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. .
       PROCEDURE DIVISION.
       M.
           DISPLAY "K".
           STOP RUN.
      *>--- test
      *> id: pb5170_lone_second_period_2002
      *> rules: [SR-12.3.5.3-1, SR-12.3.6.3-4, SR-12.3.7.3-31]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5170 - each configuration paragraph written as its header, its period and a second period with
      *> no entry. §2023:12.3.5.3 SR1, §2023:12.3.6.3 SR4 and §2023:12.3.7.3 SR31 let the second period be omitted when
      *> nothing is written, so writing it is the format's full spelling (the 2002 text's 12.2.4.2 SR1, 12.2.5.2 SR4
      *> and 12.2.6.2 SR27 the same). The program compiles and runs: K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5170LP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. .
       OBJECT-COMPUTER. .
       SPECIAL-NAMES. .
       PROCEDURE DIVISION.
       M.
           DISPLAY "K".
           GOBACK.
       END PROGRAM PB5170LP.
