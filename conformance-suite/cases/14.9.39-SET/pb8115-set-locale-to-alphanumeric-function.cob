*>--- conformance-case
*> id: pb8115-set-locale-to-alphanumeric-function
*> rules: [SR-14.9.39.3-27, 2002-SR-14.8.35.2-26, 2014-SR-14.9.35.2-27]
*> source-format: free
*>---
*> Identifier-10 "shall reference an elementary data item of category data-pointer" (§2023:14.9.39.3 SR27; §2014:14.9.35.2 SR27;
*> §2002:14.8.35.2 SR26). UPPER-CASE is an alphanumeric function (§2023:15.2).
*> The control is pb8115_set_locale_to_function_identifier.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8115LA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    SET LOCALE LC_ALL TO FUNCTION UPPER-CASE(L)
    STOP RUN.
END PROGRAM PB8115LA.
