*>--- conformance-case
*> id: format_record_less_operand_entry_2002
*> rules: [2002-GR-13.16.22.3-2, 2014-GR-13.18.24.3-2, GR-13.18.24.4-2]
*> accept: {from: 2002}
*> constructs: [format-clause-2002]
*> requires: [A.3-23, A.4.8, A.4.13]
*> source-format: free
*>---
*> ISO/IEC 1989:2002 13.16.22.3 GR2 c): "If there are no record description entries associated with the file description entry, the record description entry
*> or data description entry that is selected depends on the input-output operation as follows: 1. If the input-output statement is a READ statement, it is the
*> data description entry of the identifier that is specified in the INTO phrase of that READ statement. 2. If the input-output statement is a WRITE or REWRITE
*> statement and an identifier is specified in the FROM phrase, it is the data description entry of that identifier. 3. ... and a literal is specified in the FROM
*> phrase, an implicit data description entry that describes the literal". GR3 then formats the elementary data description entries of the selected entry and GR11
*> restores them "when read with the same FORMAT clause". F has no record description entry, so each statement's operand is the entry: a subordinate group of a
*> record (O-GRP, whose first two bytes lie outside it), an elementary binary item, an alphanumeric literal (PIC X(7)) and a national literal (PIC N(3)) are written
*> and read back through four different entries of one file. FORMAT BIT DATA: no item is of usage bit, so GR7 transfers each as it is
*> and every comparison is exact (the CHARACTER NUMERIC form's bytes are the implementor's). Why it can fail: the file refused as having nothing to format, one entry used for every statement, an
*> entry laid out from its record's first byte and not its own, or a literal's implicit entry not described.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRL02.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRL02.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT BIT DATA.
WORKING-STORAGE SECTION.
01 WS-OUT.
    05 FILLER   PIC X(2) VALUE "ZZ".
    05 O-GRP.
       10 O-TEXT   PIC X(5).
       10 O-ZONED  PIC S9(4).
       10 O-BIN    PIC S9(4) COMP.
       10 O-PACK   PIC S9(5)V99 PACKED-DECIMAL.
01 WS-IN.
    05 I-TEXT   PIC X(5).
    05 I-ZONED  PIC S9(4).
    05 I-BIN    PIC S9(4) COMP.
    05 I-PACK   PIC S9(5)V99 PACKED-DECIMAL.
01 WS-NUM-OUT PIC S9(4) COMP VALUE -1234.
01 WS-NUM-IN  PIC S9(4) COMP.
01 WS-LIT-IN  PIC X(7).
01 WS-NAT-IN  PIC N(3).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "ALPHA" TO O-TEXT.
    MOVE -12 TO O-ZONED.
    MOVE -300 TO O-BIN.
    MOVE -1234.56 TO O-PACK.
    WRITE FILE F FROM O-GRP.
    WRITE FILE F FROM WS-NUM-OUT.
    WRITE FILE F FROM "LITERAL".
    WRITE FILE F FROM N"ABC".
    CLOSE F.
    OPEN INPUT F.
    READ F INTO WS-IN AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF I-TEXT = "ALPHA" AND I-ZONED = -12 AND I-BIN = -300 AND I-PACK = -1234.56
        DISPLAY "GROUP RESTORED"
    ELSE
        DISPLAY "GROUP WRONG"
    END-IF.
    READ F INTO WS-NUM-IN AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF WS-NUM-IN = -1234
        DISPLAY "ELEMENTARY RESTORED"
    ELSE
        DISPLAY "ELEMENTARY WRONG"
    END-IF.
    READ F INTO WS-LIT-IN AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF WS-LIT-IN = "LITERAL"
        DISPLAY "LITERAL RESTORED"
    ELSE
        DISPLAY "LITERAL WRONG"
    END-IF.
    READ F INTO WS-NAT-IN AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF WS-NAT-IN = N"ABC"
        DISPLAY "NATIONAL LITERAL RESTORED"
    ELSE
        DISPLAY "NATIONAL LITERAL WRONG"
    END-IF.
    CLOSE F.
    STOP RUN.
