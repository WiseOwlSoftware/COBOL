*>--- conformance-case
*> id: pb8115_set_locale_to_function_identifier
*> rules: [SR-14.9.39.3-27, 2002-SR-14.8.35.2-26, 2014-SR-14.9.35.2-27]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> Identifier-10 "shall reference an elementary data item of category data-pointer" (§2023:14.9.39.3 SR27; §2014:14.9.35.2 SR27;
*> §2002:14.8.35.2 SR26). A user-defined function whose returning item is a data-pointer gives such an item, so its
*> function-identifier may be identifier-10. The function saves the current locale and returns the pointer to it, and the
*> program sets the locale to what it returned, which leaves it as it was.
*> WHY IT CAN FAIL: an operand position that takes only a data-name refuses the function-identifier; one that does not evaluate it
*> does not print CALLED.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8115LF.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE POINTER.
PROCEDURE DIVISION RETURNING R.
MAIN-F.
    DISPLAY "CALLED"
    SET R TO LOCALE LC_ALL
    GOBACK.
END FUNCTION PB8115LF.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB8115L.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB8115LF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    SET LOCALE LC_ALL TO FUNCTION PB8115LF
    SET LOCALE LC_COLLATE TO PB8115LF
    DISPLAY "SET"
    STOP RUN.
END PROGRAM PB8115L.
