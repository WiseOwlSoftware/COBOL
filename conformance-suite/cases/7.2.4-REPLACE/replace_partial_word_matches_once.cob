*>--- conformance-case
*> id: replace_partial_word_matches_once
*> rules: [GR-7.2.4.4-8, 2014-GR-7.2.3.3-8, 2002-GR-7.1.3.3-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:7.2.4.4 GR8f (§2014:7.2.3.3 GR8f, §2002:7.1.3.3 GR8f): after a match of partial-word-1 "The source text-word
*> immediately following the rightmost text-word that participated in the match is then considered as the leftmost source
*> text-word."
*> PA-X-SB matches the first operand and becomes QA-X-SB. The comparison goes on with the next text-word, so the second
*> operand, which matches this word too, changes nothing: "one". ZA-X-SB matches only the second operand, which the
*> second DISPLAY shows in effect: "tail". In the third the two words follow each other, each compared with both operands.
*> Fails if every operand is applied to the word in turn: PA-X-SB would be QA-X-TB, "both".
IDENTIFICATION DIVISION.
PROGRAM-ID. RPLPWONE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 QA-X-SB PIC X(4) VALUE "one ".
01 QA-X-TB PIC X(4) VALUE "both".
01 ZA-X-TB PIC X(4) VALUE "tail".
PROCEDURE DIVISION.
MAIN-P.
    REPLACE LEADING ==PA== BY ==QA== TRAILING ==SB== BY ==TB==.
    DISPLAY PA-X-SB
    DISPLAY ZA-X-SB
    DISPLAY PA-X-SB ZA-X-SB
    STOP RUN.
