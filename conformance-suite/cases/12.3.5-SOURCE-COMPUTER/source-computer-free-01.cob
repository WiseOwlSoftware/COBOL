*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3370-source-computer-reserved-word-clause
*> rules: [FMT-12.3.5.2]
*> portable: unverified
*>---
      *> kb/Work PB3370 - the CLOSED ISO 12.3.5.2 general format, SOURCE-COMPUTER. [computer-name-1] .
      *> GLOBAL is a reserved word the format does not print, written after the computer-name.  XYZ
      *> could be the computer-name or an unrecognized configuration paragraph, both readings fail at
      *> GLOBAL, and the parser's error-time prediction used to take the configuration section's: the
      *> refusal was a bare COBOL0307.  It is now refused BY NAME in the SOURCE-COMPUTER paragraph's
      *> format (COBOL1970), the one diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3370SG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3370SG".
           STOP RUN.
*>--- test
*> id: pb830-source-computer-unrecognized-clause
*> rules: [FMT-12.3.5.2]
*> portable: unverified
*>---
      *> kb/Work PB830 - the CLOSED ISO 12.3.5.2 general format, SOURCE-COMPUTER. [computer-name-1] .
      *> (RENDERED from the printed page, PDF p314 / folio 284).  After the computer-name the grammar
      *> had a `~DOT` token SINK, kept for the deleted '85 WITH DEBUGGING MODE clause and never gated,
      *> so this program compiled CLEAN and RAN at every edition with WIBBLE WOBBLE discarded.  ISO
      *> 4.2.2 ("An implementation shall provide a warning mechanism ... to indicate violations of the
      *> general formats and the explicit syntax rules of standard COBOL") makes the word a violation
      *> to be NAMED: COBOL1970.  Rejected at 85 as well: X3.23-1985's SOURCE-COMPUTER admits only
      *> WITH DEBUGGING MODE after the name, and neither word is reserved at any edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB830SC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-370 WIBBLE WOBBLE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB830SC".
           STOP RUN.
*>--- test
*> id: pb3370-source-computer-period-missing
*> rules: [FMT-12.3.5.2, SR-12.3.5.3-1]
*> portable: unverified
*>---
      *> kb/Work PB3370 - ISO 12.3.5.3 SR1 lets the second period of SOURCE-COMPUTER. [computer-name-1] .
      *> go only when computer-name-1 is not specified.  Here the name is written and its period is not:
      *> the grammar superset-parses the period (so the name's prediction commits to the paragraph) and
      *> ClosedFormatPass refuses its absence BY NAME at the name (COBOL3408), at every edition, where
      *> it used to be a bare COBOL0307 at the next paragraph's header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3370SP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ
       OBJECT-COMPUTER. XYZ.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3370SP".
           STOP RUN.
*>--- test
*> id: pb78_object_computer_optional_name
*> rules: [SR-12.3.5.3-1, SR-12.3.6.3-4, GR-12.3.6.4-2, GR-12.3.6.4-3, GR-12.3.6.4-6, GR-12.3.6.4-9, GR-12.3.6.4-11, FMT-12.3.5.2, FMT-12.3.6.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB78 - ISO 12.3.6.2: OBJECT-COMPUTER. [computer-name-1] [ | CHARACTER CLASSIFICATION ... | PROGRAM COLLATING
      *> SEQUENCE ... | ] . - computer-name-1 is OPTIONAL and the clauses may follow the paragraph's period directly
      *> (the figure notes: zero or more of the two clauses, each at most once, in any order); 12.3.5.2 makes
      *> SOURCE-COMPUTER's name optional too, and 12.3.5.3 SR1 / 12.3.6.3 SR4 let the second period go when nothing
      *> follows. `OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS REV.` was `unexpected 'PROGRAM'` - the grammar
      *> hung the clause off a required name (X3.23-1985's shape; the name-less clause form is the 2002 relaxation,
      *> gated below 2002 as computer-name-optional-2002). 12.3.6.4 GR3: with no computer-name the object computer is
      *> the implementor's - the same one; GR9/GR11: the PROGRAM COLLATING SEQUENCE governs alphanumeric comparisons,
      *> so REV ("B" before "A") makes "A" > "B" - the observable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB78OCN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           IF X > "B"
               DISPLAY "PCS=REV"
           ELSE
               DISPLAY "PCS=NATIVE"
           END-IF.
           GOBACK.
END PROGRAM PB78OCN.
