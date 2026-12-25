*>--- conformance-case
*> id: value_is_not_edited_nor_justified
*> rules: [2014-GR-13.18.63.3-7, 2014-SR-13.18.63.2-8,
*>    2002-GR-13.16.61.3-7, GR-13.18.63.4-7, SR-13.18.63.3-11, 2002-SR-13.16.61.2-8,
*>    GR-14.9.20.4-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.63.4 GR7: each literal is aligned as a move aligns it,
*> "except that initialization is not affected by a JUSTIFIED clause and no
*> editing takes place". §2023:13.18.63.3 SR11: the editing characters of
*> an alphanumeric-edited or national-edited item "do not cause editing of
*> the initial value when the data item is initialized". The rules are GR7
*> and SR8 of §2014:13.18.63 and §2002:13.16.61.
*> J has its two characters at the left, and a MOVE of the same literal
*> puts them at the right. E, with the picture XX/XX, has ABCD and a space,
*> and a MOVE gives AB/CD. The same for the national item. The elements of
*> T show the same for the table format.
*> INITIALIZE with the VALUE phrase then gives each item its initial value
*> again (§2023:14.9.20.4 GR6a.3): the sending-operand "produces the
*> same result as the initial value of the data item as produced by the
*> application of the VALUE clause". A move of the literal itself puts AB
*> at the right and gives AB/CD.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALPLAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  J PIC X(4) JUSTIFIED RIGHT VALUE "AB".
01  E PIC XX/XX VALUE "ABCD".
01  NE PIC NN/NN VALUE N"ABCD".
01  T.
    05  TJ PIC X(4) JUSTIFIED RIGHT OCCURS 2 TIMES VALUE "AB" FROM (1).
    05  TE PIC XX/XX OCCURS 2 TIMES VALUE "ABCD" FROM (1).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "VALUE [" J "] [" E "]"
    DISPLAY "TABLE [" TJ (2) "] [" TE (2) "]"
    IF NE = N"ABCD " DISPLAY "NATIONAL VALUE NOT EDITED" ELSE DISPLAY "NATIONAL VALUE EDITED" END-IF
    MOVE "AB" TO J TJ (2)
    MOVE "ABCD" TO E TE (2)
    MOVE N"ABCD" TO NE
    DISPLAY "MOVE  [" J "] [" E "]"
    DISPLAY "TABLE [" TJ (2) "] [" TE (2) "]"
    IF NE = N"AB/CD" DISPLAY "NATIONAL MOVE EDITED" ELSE DISPLAY "NATIONAL MOVE NOT EDITED" END-IF
    INITIALIZE J E T ALL TO VALUE
    DISPLAY "INIT  [" J "] [" E "]"
    DISPLAY "TABLE [" TJ (2) "] [" TE (2) "]"
    STOP RUN.
