*>--- conformance-case
*> id: seconds-from-formatted-time-boolean-format
*> rules: [AR-15.79.3-1, 2014-AR-15.74.2-1]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: literal_formats_of_the_date_and_time_functions
*> source-format: free
*>---
*> §2023:15.79.3 AR1, §2014:15.74.2 AR1: "Argument-1 shall be a
*> national or alphanumeric literal." Argument-1 of SECONDS-FROM-FORMATTED-TIME
*> is a boolean literal: a literal, of another class.
*> BD is boolean too, so that argument-2 has the type of argument-1. It
*> stands on the next line: what a compiler says of it is no flag here.
*> Fails in a compiler that asks for a literal of any class.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFFTBOOL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F-DATE PIC X(8) VALUE "YYYYMMDD".
01 F-TIME PIC X(6) VALUE "hhmmss".
01 F-BOTH PIC X(15) VALUE "YYYYMMDDThhmmss".
01 D8 PIC X(8) VALUE "20240229".
01 D0 PIC X(8) VALUE "16010102".
01 ND8 PIC N(8) VALUE N"20240229".
01 T6 PIC X(6) VALUE "000000".
01 NT6 PIC N(6) VALUE N"000000".
01 BD PIC 1(4) VALUE B"0101".
01 E PIC X(8).
01 R PIC 9(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH (FUNCTION FORMATTED-CURRENT-DATE ("YYYYMMDDThhmmss")) TO R MOVE R TO E
    DISPLAY "CURRENT   " E
    MOVE FUNCTION LENGTH (FUNCTION FORMATTED-DATE ("YYYYMMDD" 1)) TO R MOVE R TO E
    DISPLAY "DATE      " E
    MOVE FUNCTION LENGTH (FUNCTION FORMATTED-DATETIME ("YYYYMMDDThhmmss" 1 1)) TO R MOVE R TO E
    DISPLAY "DATETIME  " E
    MOVE FUNCTION LENGTH (FUNCTION FORMATTED-TIME ("hhmmss" 1)) TO R MOVE R TO E
    DISPLAY "TIME      " E
    MOVE FUNCTION INTEGER-OF-FORMATTED-DATE ("YYYYMMDD" D0) TO R MOVE R TO E
    DISPLAY "INTEGER   " E
    MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME (B"0101" *> <<
        BD) TO R MOVE R TO E
    DISPLAY "SECONDS   " E
    MOVE FUNCTION TEST-FORMATTED-DATETIME ("YYYYMMDD" D8) TO R MOVE R TO E
    DISPLAY "TEST      " E
    MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME ("hhmmss" T6) TO R MOVE R TO E
    DISPLAY "SECONDS 2 " E
    MOVE FUNCTION TEST-FORMATTED-DATETIME ("YYYYMMDD" D8) TO R MOVE R TO E
    DISPLAY "TEST 2    " E
    MOVE FUNCTION TEST-FORMATTED-DATETIME (N"YYYYMMDD" ND8) TO R MOVE R TO E
    DISPLAY "TEST N    " E
    STOP RUN.
