*>--- conformance-case
*> id: implements_currency_symbol_differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3,
*>    GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3) a) for the formal parameter and 6) a) for the returning item: "Currency symbols match if and only
*> if the corresponding currency strings are the same."
*> The currency string is EUR in the interface and in the class. Its currency symbol is $ in the interface and U in the
*> class, so $$9 and UU9 match, and the class conforms to the interface.
*> Fails if a compiler compares the characters of the PICTURE character-strings before the currency strings.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD41I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $$9.
01 R PIC $$9.
PROCEDURE DIVISION USING P RETURNING R.
END METHOD M.
END INTERFACE ICD41I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD41C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
REPOSITORY.
    CLASS BASE
    INTERFACE ICD41I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD41I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC UU9.
01 R PIC UU9.
PROCEDURE DIVISION USING P RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD41C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD41M.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "THE CLASS CONFORMS"
    STOP RUN.
END PROGRAM ICD41M.
