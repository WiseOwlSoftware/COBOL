*>--- conformance-case
*> id: pb563-validate-value-format5-no-connective
*> rules: [GR-13.18.63.4-24, SR-13.18.63.3-39, GR-13.16.4-4,
*>    2014-GR-13.16.3-4, 2014-SR-13.18.63.2-32]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB563 - the CONNECTIVE-LESS spelling of the §2023:13.18.63 format-5 content-validation entry.
*> The printed Format 5 (rendered from the PDF, page 546 = printed 516) brackets the connective:
*> `{ VALUE | VALUES } { literal-5 [ THROUGH literal-6 ] } ... [ IN alphabet-name-1 ] [ IS | ARE ]
*> { INVALID | VALID } [ WHEN condition-1 ]` - so `VALUES 10 THRU 20 VALID.` is the standard's own spelling
*> (SR39: the word ARE "may be specified"), not a vendor one.
*> A named content-validation entry is also an ordinary condition-name (§2023:13.16.4 GR4: "the condition-name
*> has the same meaning as in Format 3 and may be used in the same way"): F is 15, inside 10 THRU 20, so F-OK
*> is true and the program displays YES.
*> WHY IT EXISTS: PB563 measured the connective-less entry compiling with no diagnostic and a reference to the
*> condition-name then leaking `error CS0103: The name 'VALIDL' does not exist in the current context` out of
*> Roslyn. The cause was VALID sitting as an UNGUARDED cobolWord alternative while 8.9 reserves it, so the
*> greedy VALUE operand loop ate it as a constant-name; kb/Work PB693 made the 8.9 reservation gate DERIVED
*> (`{userWordHere("VALID")}?`). The condition-name is REFERENCED on purpose: that is the half that reached
*> the backend.
*> 2002+ ONLY: below COBOL-2002 VALID is an ordinary user-defined word (8.9), so `VALUES 10 THRU 20 VALID.`
*> is an ordinary syntax error there (COBOL1639, "the VALUE operand 'VALID' is not a literal").
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB563NC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC 9(2) VALUE 15.
   88 F-OK VALUES 10 THRU 20 VALID.
PROCEDURE DIVISION.
MAIN-P.
    IF F-OK
       DISPLAY "YES"
    END-IF.
    STOP RUN.
