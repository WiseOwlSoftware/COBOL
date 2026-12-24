*>--- conformance-case
*> id: listing_directives_in_the_listing
*> rules: [2002-GR-7-p6, 2002-GR-7.2.15.2-2, 2002-GR-7.2.15.2-3, 2002-GR-7.2.15.2-4,
*>     2002-GR-7.2.15.2-5, 2002-GR-7.2.16.3-2,
*>     2014-GR-7.3.16.2-2, 2014-GR-7.3.16.2-3, 2014-GR-7.3.16.2-4, 2014-GR-7.3.16.2-5,
*>     2014-GR-7.3.17.3-2]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:7 p6: "The implementor defines the stage during which actions associated with listings, if any, take place".
*> §2002:7.2.15.2 GR2: "The default LISTING directive is '>>LISTING ON'." §2002:7.2.15.2 GR3: "Each LISTING directive
*> shall be listed, even if the listing is being suppressed by a LISTING directive." §2002:7.2.16.3 GR2: "If a source
*> listing is being produced, a PAGE directive shall cause page ejection followed by listing of the PAGE directive."
*> §2002:7.2.15.2 GR1: "Whether the compiler produces a source listing is implementor defined". The rules of 2014 are
*> the same (§2014:7.3.16.2 GR1 to GR5, §2014:7.3.17.3 GR2). WiseOwl COBOL's
*> determination (docs/CONFORMANCE.md 2002-DOC-B.1-90 and 2002-DOC-B.1-165): a listing is written on request, after the
*> compilation, and applies the directives the text manipulation stage met. The test compiles with its listing, and the
*> program reads it: a line before any directive is listed (M-ONE), the line under LISTING OFF is not (GR4, M-TWO), the one after LISTING ON is (GR5, M-THREE), each
*> LISTING directive is, and PAGE starts a page and is listed on it. The rows are ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. LSTDIR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LST ASSIGN TO "listing_directives_in_the_listing.lst".
DATA DIVISION.
FILE SECTION.
FD  LST.
01  ONE-CH PIC X.
WORKING-STORAGE SECTION.
01 AT-END PIC X VALUE "N".
01 STAGE PIC X VALUE "W".
01 N PIC 999 VALUE 0.
01 T PIC 99.
01 L PIC X(132) VALUE SPACES.
01 PG PIC X VALUE "N".
01 M-ONE PIC X.
>>LISTING OFF
01 M-TWO PIC X.
>>LISTING ON
01 M-THREE PIC X.
>>PAGE
01 M-FOUR PIC X.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN INPUT LST
    PERFORM UNTIL AT-END = "Y"
        READ LST
            AT END MOVE "Y" TO AT-END
            NOT AT END
                EVALUATE ONE-CH
                    WHEN X"0A" PERFORM SHOW-LINE
                    WHEN X"0C" MOVE "Y" TO PG
                    WHEN OTHER
                        IF N < 132
                            ADD 1 TO N
                            MOVE ONE-CH TO L (N:1)
                        END-IF
                END-EVALUATE
        END-READ
    END-PERFORM
    CLOSE LST
    STOP RUN.
SHOW-LINE.
    IF STAGE = "W"
        MOVE 0 TO T
        INSPECT L TALLYING T FOR ALL "01 M-ONE"
        IF T > 0 MOVE "S" TO STAGE MOVE "N" TO PG END-IF
    END-IF
    IF STAGE = "S"
        IF PG = "Y" DISPLAY "NEW PAGE" MOVE "N" TO PG END-IF
        MOVE 0 TO T
        INSPECT L TALLYING T FOR ALL "01 M-" ALL ">>"
        IF T > 0 DISPLAY L (8:40) END-IF
        MOVE 0 TO T
        INSPECT L TALLYING T FOR ALL "01 M-FOUR"
        IF T > 0 MOVE "Y" TO AT-END END-IF
    END-IF
    MOVE SPACES TO L
    MOVE 0 TO N.
