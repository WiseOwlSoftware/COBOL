*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3604-cce-not-equal-operator-below-2014
*> rules: [SR-8.3.2.4.2-2, SR-7.3.8.2-1, SR-8.7.5.2-11]
*> portable: unverified
*>---
*> kb/Work PB3604. ISO 7.3.8.2 SR1 a): a constant-conditional relation "shall be formed according to the rules in 8.8.4.2",
*> so the symbol <> is the relational operator of 8.7.5.2 SR11 ("<> is an abbreviation for NOT EQUAL") in a >>IF as in a
*> statement, and an introduction of the same edition: COBOL-2014 (the 2002 text's clause 8.7.5.2 ends its abbreviation
*> rules at <=; Annex D.3 item 16 of the 2009 committee draft adds the symbol). The >>IF operand is a fragment the
*> compilation-unit walk never reaches, so the gate has a second asker (RelationalOperatorGate, called by the
*> conditional-compilation stage per evaluated fragment); before this the directive lane had none and the program below
*> compiled clean at 2002. The directive facility itself is a 2002 introduction (VCR row 7.21), so 2002 is the one edition
*> below 2014 where the operator is the only fault.
*>   cite.py --check 7.3.8.2 "The condition shall be formed according to the rules in 8.8.4.2, Simple relation conditions."
*>     -> OK 7.3.8.2 1) a)
*>   cite.py --find "<> is an abbreviation for NOT EQUAL." -> 8.7.5.2 11)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3604C.
       PROCEDURE DIVISION.
       MAIN.
       >>IF 5 <> 3
           DISPLAY "NE".
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1459-not-equal-operator-below-2014
*> rules: [SR-8.3.2.4.2-2, SR-8.7.5.2-11]
*> portable: unverified
*>---
*> ISO 8.7.5.2 SR11 (cite.py --check 8.7.5.2 "<> is an abbreviation for NOT EQUAL"; cite.py --find places the sentence at
*> SR11) and 8.3.2.4.2 2) ("<>" - "Relational operator - not equal"). COBOL-85's relational operators are the six
*> GREATER / LESS / EQUAL forms with their symbols and NOT, and so are the 2002 text's (its clause 8.7.5.2 ends the
*> abbreviation rules at <=); <> is a COBOL-2014 introduction (Annex D.3 item 16 of the 2009 committee draft; kb/Work
*> PB1459, PB3604; VCR row 7.26), so it is refused at 85 and at 2002 and accepted from 2014. The word form NOT EQUAL TO
*> is COBOL-85 and stays legal (the positive twin is 8.3.2.4.2-Required-words/l1c26_relational_operator_not_equal_symbol,
*> accepted at 2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1459N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           IF A <> 3 DISPLAY "NE".
           STOP RUN.
