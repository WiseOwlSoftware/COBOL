*>--- conformance-case
*> id: letter-without-a-mapping-in-annex-d-is-not-folded
*> rules: [2002-GR-8.1.2.1-4]
*> flag: {kind: syntax, at: [2002], why: "the two names are in the source text, and the second is declared nowhere"}
*> control: letter_without_a_mapping_in_annex_d
*> source-format: free
*>---
*> §2002:8.1.2.1 GR4c: "An uppercase extended letter is treated as though it were folded to its corresponding lowercase
*> extended letter in accordance with the case mapping described in Annex D, if any." The lists of §2002:D.2.1 and
*> §2002:D.2.2 have no pair for 2160, ROMAN NUMERAL ONE, so the name with it is not the name with 2170, SMALL ROMAN
*> NUMERAL ONE, and the MOVE statement refers to a name that no entry declares.
*> Where the compile-time character set lacks the two characters, no word may hold them (§2002:8.1.2.1 GR4a), so the
*> marked line is illegal in every implementation.
*> Fails if a compiler folds by the case mapping of Unicode, or by that of a later edition, which has the pair (§2014:C.2).
IDENTIFICATION DIVISION.
PROGRAM-ID. ANNDROM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XⅠY PIC X(8) VALUE "ACCEPTED".
01 W PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE XⅰY TO W  *> <<
    DISPLAY W
    STOP RUN.
