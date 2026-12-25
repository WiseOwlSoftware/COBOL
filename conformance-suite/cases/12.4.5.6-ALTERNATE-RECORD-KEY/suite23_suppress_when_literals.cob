*>--- conformance-case
*> id: suite23_suppress_when_literals
*> rules: [SR-12.4.5.6.3-7, GR-12.4.5.6.4-6, FMT-12.4.5.1,
*>    FMT-12.4.5.6.2, GR-14.9.51.4-41]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> §2023:12.4.5.6.3 SR7: "Literal-1 shall be an alphanumeric literal, a national literal, or a figurative constant,
*> and shall be of the same category as data-name-1 or data-name-2. If ALL literal is specified, the literal shall be
*> one character long." §2023:12.4.5.6.4 GR6: "Literal-1 establishes the key suppression value for this alternate
*> record key for WRITE and REWRITE statements. Alternate record key suppression specifies that an alternate record
*> key access path to a particular record shall not be provided when the value of data-name-1 or record-key-name-1 in
*> that record is equal to literal-1."
*> The four alternate keys have one literal of each kind: "XX", N"YY", SPACES and ALL "Z". Record 1 has the
*> suppression value in every key, record 2 in none. READ by each key finds the record 2 and does not find the
*> record 1 (23), which the prime key still finds. Then REWRITE puts "XX" in the first key of the record 2: the old
*> value and the suppressed one are both not found.
*> Record 3 has the suppression value in the first key alone: READ by the second key finds it. Fails if a record that
*> is suppressed for one alternate key is left out of every other one.
*> The keys are set before every READ: after an unsuccessful READ the content of the record area is undefined
*> (§2023:14.9.30.4 GR18), and after a REWRITE the record is no longer available in it (§2023:14.9.35.4 GR6).
*> Fails if a kind of literal is refused, if a record is found by a suppressed value, if the record itself is
*> left out, or if REWRITE takes no notice of the clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SUPP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23SUPP.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS F-KEY
        ALTERNATE RECORD KEY IS A-TXT WITH DUPLICATES SUPPRESS WHEN "XX"
        ALTERNATE RECORD KEY IS A-NAT WITH DUPLICATES SUPPRESS WHEN N"YY"
        ALTERNATE RECORD KEY IS A-SPC WITH DUPLICATES SUPPRESS WHEN SPACES
        ALTERNATE RECORD KEY IS A-ALL WITH DUPLICATES SUPPRESS WHEN ALL "Z"
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC.
    05 F-KEY PIC X.
    05 A-TXT PIC X(2).
    05 A-NAT PIC N(2).
    05 A-SPC PIC X(2).
    05 A-ALL PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 WHICH PIC X(14) VALUE SPACES.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "1" TO F-KEY
    PERFORM SET-SUPPRESSED
    WRITE F-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    MOVE "2" TO F-KEY
    PERFORM SET-OTHERS
    WRITE F-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    MOVE "3" TO F-KEY
    MOVE "XX" TO A-TXT
    MOVE N"EE" TO A-NAT
    MOVE "FF" TO A-SPC
    MOVE "GG" TO A-ALL
    WRITE F-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE F
    OPEN I-O F
    MOVE "1" TO F-KEY
    READ F KEY IS F-KEY INVALID KEY CONTINUE END-READ
    DISPLAY "PRIME KEY 1 " ST
    MOVE N"EE" TO A-NAT
    READ F KEY IS A-NAT INVALID KEY DISPLAY "SECOND KEY " ST NOT INVALID KEY DISPLAY "SECOND KEY RECORD " F-KEY END-READ
    DISPLAY "SUPPRESSED VALUES"
    MOVE "SET-SUPPRESSED" TO WHICH
    PERFORM READ-ALL
    DISPLAY "OTHER VALUES"
    MOVE "SET-OTHERS" TO WHICH
    PERFORM READ-ALL
    MOVE "2" TO F-KEY
    READ F KEY IS F-KEY INVALID KEY DISPLAY "NO RECORD 2" END-READ
    MOVE "XX" TO A-TXT
    REWRITE F-REC INVALID KEY DISPLAY "REFUSED" END-REWRITE
    DISPLAY "AFTER REWRITE " ST
    MOVE "XX" TO A-TXT
    READ F KEY IS A-TXT INVALID KEY DISPLAY "XX " ST NOT INVALID KEY DISPLAY "XX RECORD " F-KEY END-READ
    MOVE "AA" TO A-TXT
    READ F KEY IS A-TXT INVALID KEY DISPLAY "AA " ST NOT INVALID KEY DISPLAY "AA RECORD " F-KEY END-READ
    CLOSE F
    STOP RUN.
SET-SUPPRESSED.
    MOVE "XX" TO A-TXT
    MOVE N"YY" TO A-NAT
    MOVE SPACES TO A-SPC
    MOVE "ZZ" TO A-ALL.
SET-OTHERS.
    MOVE "AA" TO A-TXT
    MOVE N"BB" TO A-NAT
    MOVE "CC" TO A-SPC
    MOVE "DD" TO A-ALL.
READ-ALL.
    PERFORM SET-KEYS
    READ F KEY IS A-TXT INVALID KEY DISPLAY "LITERAL " ST NOT INVALID KEY DISPLAY "LITERAL RECORD " F-KEY END-READ
    PERFORM SET-KEYS
    READ F KEY IS A-NAT INVALID KEY DISPLAY "NATIONAL " ST NOT INVALID KEY DISPLAY "NATIONAL RECORD " F-KEY END-READ
    PERFORM SET-KEYS
    READ F KEY IS A-SPC INVALID KEY DISPLAY "SPACES " ST NOT INVALID KEY DISPLAY "SPACES RECORD " F-KEY END-READ
    PERFORM SET-KEYS
    READ F KEY IS A-ALL INVALID KEY DISPLAY "ALL " ST NOT INVALID KEY DISPLAY "ALL RECORD " F-KEY END-READ.
SET-KEYS.
    IF WHICH = "SET-SUPPRESSED" PERFORM SET-SUPPRESSED ELSE PERFORM SET-OTHERS END-IF.
