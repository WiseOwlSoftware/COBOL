*>--- conformance-case
*> id: numeric_category_set_and_not_used
*> rules: [GR-8.2.1-p13, 2014-GR-8.2-p13, 2002-GR-8.2-p13]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:8.2.1, §2014:8.2, §2002:8.2: "The locale categories LC_MESSAGES and LC_NUMERIC are not used directly by COBOL; however, the
*> ability to set and query these locale categories is provided so that applications may use it."
*>  NOT USED  editing without a LOCALE phrase writes 1234.5 by the picture 9,999.99 as 1,234.50 (the comma and the period are
*>            simple insertion and the decimal point), whatever locale has given LC_NUMERIC and LC_MESSAGES. The LC_NUMERIC of
*>            SUITE-DISTINCT-LC-NUMERIC has another decimal_point than the period and another thousands_sep than the comma.
*>  QUERY     SET pointer TO LOCALE LC_ALL saves the current locale, these two categories included, and SET LOCALE LC_NUMERIC
*>            LC_MESSAGES TO pointer takes them back from it.
*> Fails if a category name is refused, or if numeric editing takes a separator from LC_NUMERIC.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24LNUM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-DISTINCT-LC-NUMERIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE POINTER.
01 V PIC 9(4)V99 VALUE 1234.5.
01 ED PIC 9,999.99.
PROCEDURE DIVISION.
MAIN-P.
    SET LOCALE LC_NUMERIC TO L1
    SET LOCALE LC_MESSAGES TO L1
    MOVE V TO ED
    DISPLAY "L1    " ED
    SET P TO LOCALE LC_ALL
    SET LOCALE LC_NUMERIC LC_MESSAGES TO L2
    MOVE V TO ED
    DISPLAY "L2    " ED
    SET LOCALE LC_NUMERIC LC_MESSAGES TO P
    MOVE V TO ED
    DISPLAY "SAVED " ED
    STOP RUN.
