*>--- conformance-case
*> id: 2002-GR-14_8_44_3-18
*> rules: [2002-GR-14.8.44.3-18]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.44.3 GR18: "the result of the execution of this statement is undefined, even if they are defined by the
*> same data description entry". WiseOwl COBOL's determination (docs/CONFORMANCE.md D-UNS1): UNSTRING runs in place, and
*> each receiving item is stored before the sending item is examined for the next. AAA goes to the item that starts at
*> position 5 of the sending item, which then holds "AAA,AAA CCC"; the second scan starts at position 5, finds no comma,
*> and gives AAA CCC to the second item. The third is not acted upon. A copy of the sending item taken first would give
*> BBB and CCC. The row is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNSOVER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-REC.
   05 WS-F1 PIC X(4) VALUE "AAA,".
   05 WS-F2 PIC X(4) VALUE "BBB,".
   05 WS-F3 PIC X(3) VALUE "CCC".
01 WS-B PIC X(7) VALUE "zzzzzzz".
01 WS-C PIC X(3) VALUE "zzz".
PROCEDURE DIVISION.
MAIN-PARA.
    UNSTRING WS-REC DELIMITED BY ","
        INTO WS-F2 WS-B WS-C
    END-UNSTRING
    DISPLAY "[" WS-REC "][" WS-B "][" WS-C "]"
    STOP RUN.
