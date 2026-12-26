*>--- conformance-case
*> id: digit_outside_the_digits_list_of_2014
*> rules: [2014-GR-B.3.1-T1.57]
*> flag: {kind: syntax, at: [2014], why: "the word and its characters are in the source text"}
*> control: 2014-GR-B_3_1-T1_57
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:8.1.2.1 GR4: "The set of extended letters consists of characters from the repertoire specified in Annex B", and
*> the row "Digits:" of §2014:B.3.1 lists the digits by ranges, the last of them 1810-1819. U+1946 (Limbu digit zero) is
*> in none of them, nor in another row. So the word that holds it is illegal whatever the compile-time character set is.
*> The control has every digit of the ranges.
*> Fails if every decimal digit of the character set is taken for the row.
IDENTIFICATION DIVISION.
PROGRAM-ID. DIGOUT14.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ITEM-᥆ PIC X VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
END PROGRAM DIGOUT14.
