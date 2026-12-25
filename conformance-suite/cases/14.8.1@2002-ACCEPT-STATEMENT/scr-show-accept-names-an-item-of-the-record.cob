*>--- conformance-case
*> id: scr-show-accept-names-an-item-of-the-record
*> rules: [2002-GR-14.8.1.3-22, 2014-GR-14.9.1.3-22, GR-14.9.1.4-22, GR-8.3.2.2.6-p1, DOC-A.4.2-1, 2014-DOC-A.4.1-1,
*>     DOC-A.4.2-11, 2014-DOC-A.4.1-11, 2002-DOC-B.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-accept-names-an-item-of-the-record.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.3 GR22: "The ACCEPT screen statement causes the transfer of data from each elementary screen item that
*> is subordinate to screen-name-1 and is specified with the TO or USING clause to the data item referenced in the TO
*> or USING clause." The record S1 has three input items on three lines: F1, F2 in the group G2, and F3.
*> ACCEPT F3 names one elementary item: the keys XYZ go to it and WS-C holds XYZ; the other two data items keep KEP.
*> ACCEPT G2 names the group: the keys UVW go to F2; WS-A keeps KEP and WS-C keeps XYZ, since F3 is not referenced and
*> transfers nothing. ACCEPT S1 names the record: the keys ABC go to its first input item F1, and F2 and F3, which no
*> key reaches, transfer the spaces of their initial value (§2002:14.8.1.3 GR13). A compiler that accepts the whole
*> record whatever the statement names puts the first keys in WS-A and spaces in the two others.
*> The name of an elementary screen item identifies that item (§2023:8.3.2.2.6: "A data-name identifies a data item
*> described in a data description entry, a record described in a record description entry, or a screen item described
*> in a screen description entry.").
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:14.9.1.3 GR22, §2023:14.9.1.4 GR22.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWACC1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-B PIC X(3) VALUE "KEP".
01  WS-C PIC X(3) VALUE "KEP".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  F1 LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  G2.
        10  F2 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
    05  F3 LINE 3 COLUMN 1 PIC X(3) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F3 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM NAMED=" WS-A "/" WS-B "/" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    ACCEPT G2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP NAMED=" WS-A "/" WS-B "/" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "RECORD NAMED=" WS-A "/" WS-B "/" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
