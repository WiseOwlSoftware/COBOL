*>--- conformance-case
*> id: pb4703_deedit_for_floating_embedded_landing
*> rules: [GR-13.18.40.5-6, GR-13.18.40.4-14, GR-14.9.25.4-6]
*> accept: {from: 2023}
*> portable: unverified
*> source-format: free
*>---
*> NOT PORTABLE: the text does not say how an insertion symbol of one character within
*> a floating string takes a currency string of three; F1 to F3 show what WiseOwl COBOL
*> does (D-FLOAT-STRING-INSERTION).
*> kb/Work PB4703 - a floating string lands its sign (or currency string) on a simple insertion symbol
*> EMBEDDED in it, and de-editing reads the landed text back.
*> ISO/IEC 1989:2023 13.18.40.5 rule 6: "The currency symbol, the extended editing sign control symbols,
*> if specified, and the fixed editing sign control symbols '+' and '-' are used as the floating insertion
*> symbols" and "Any of the simple insertion editing symbols embedded in this string or to the immediate
*> right of this string are part of the string"; rule 6 a) lands the replacement character(s) in the
*> position(s) immediately preceding the first nonzero numeric character, "Any character positions
*> preceding this (these) insertion character(s) will contain the space character". Table 9 gives the
*> extended editing sign control symbol literal-2 for a negative value and literal-3 otherwise (13.18.40.3
*> SR12c: the unspecified side is spaces). 14.9.25.4 general rule 6 d) 1: de-editing "establishes the
*> operand's numeric value, which may be signed".
*>   An extended editing sign control symbol cannot float over an embedded insertion symbol: with a FOR
*>   phrase "Character-string-1 shall contain character-1 and only the symbols '9', '.', the currency
*>   symbol, 'P', 'V', or 'Z'" (13.18.40.3 SR12b), so the embedded landing is witnessed by the currency
*>   string below and the extended sign by the unembedded L strings (G, J).
*>   PIC $$B$$9 and PIC $$,$$9 with CURRENCY SIGN IS "USD" - the currency STRING lands on the embedded
*>   B or ',' (GR14 'cs': the first occurrence adds the string's length): 555 -> "  USD555",
*>   1555 -> "USD1 555" and "USD1,555".
*>   PIC LLL9 EDITING L FOR POSITIVE "+" - the negative text is the space (SR12c): 5 -> "  +5", -5 -> "   5".
*>   De-editing reads the sign from the landed "+" and not from the spaces of the suppressed positions.
*>   PIC --.T9 EDITING T IS "-": the floating string ends at the decimal point, so the "-" literal of T
*>   after it is not the sign: 0.5 -> "  .-5" (positive), -0.5 -> " -.-5" (the sign lands before the point).
*>   PIC LLL9 EDITING L FOR NEGATIVE IS " -" - a literal that BEGINS with a space (SR9 and SR12 limit only a
*>   literal's kind and width): the landed text is the two characters " -" at the third L, so -5 -> "   -5";
*>   5 -> the positive text is two spaces (SR12c): "    5".
identification division.
program-id. PB4703EMB.
environment division.
configuration section.
special-names.
    currency sign is "USD" with picture symbol "$".
data division.
working-storage section.
01 ca   pic $$B$$9.
01 cb   pic $$,$$9.
01 hp   pic LLL9 editing L for positive is "+".
01 ip   pic --.T9 editing T is "-".
01 ja   pic LLL9 editing L for negative is " -".
01 src  pic s9v9.
01 n    pic +9(5).
01 m    pic +9.9.
procedure division.
    move 555 to ca
    move ca to n
    display "F1[" ca "] " n
    move 1555 to ca
    move ca to n
    display "F2[" ca "] " n
    move 1555 to cb
    move cb to n
    display "F3[" cb "] " n
    move 5 to hp
    move hp to n
    display "G1[" hp "] " n
    move -5 to hp
    move hp to n
    display "G2[" hp "] " n
    move 0.5 to src
    move src to ip
    move ip to m
    display "H1[" ip "] " m
    move -0.5 to src
    move src to ip
    move ip to m
    display "H2[" ip "] " m
    move -5 to ja
    move ja to n
    display "J1[" ja "] " n
    move 5 to ja
    move ja to n
    display "J2[" ja "] " n
    stop run.
