*>--- conformance-case
*> id: digit_outside_the_digits_list
*> rules: [2002-GR-C.2.1-T1.25]
*> flag: {kind: syntax, at: [2002], why: "the word and its characters are in the source text"}
*> control: 2002-GR-C_2_1-T1_25
*> source-format: free
*>---
*> §2002:8.1.2.1 GR4: the extended letters are "characters from the repertoire specified in Annex C", and the row
*> "Digits:" of §2002:C.2.1 lists the digits by ranges, the last of them 0F20-0F29. U+1040 (Myanmar digit zero) is in
*> none of them, nor in another row. The row of 2014 has it (1040-1049). So the word that holds it is illegal whatever
*> the compile-time character set is. The control has the first and the last digit of each range.
*> Fails if every decimal digit of the character set, or the list of a later edition, is taken for the row.
IDENTIFICATION DIVISION.
PROGRAM-ID. DIGOUT02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ITEM-၀ PIC X VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
END PROGRAM DIGOUT02.
