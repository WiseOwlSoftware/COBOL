*>--- conformance-case
*> id: pb1312_value_zero_under_binary_group
*> rules: [GR-13.18.60.4-1]
*> accept: {from: 2002}
*> requires: [A.3-16]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB1312, PB8433 - an item that takes a picture-less usage from its group, with a VALUE clause and
*> condition-names.
*>
*> THE RULES. ISO §2023:13.18.60.4 GR1: "If the USAGE clause is specified or implied at a group level, it applies
*> only to each elementary item in the group." §2023:13.16.3 SR8 lets a BINARY-LONG item have no PICTURE clause, and
*> §2023:13.18.63.3 SR2 asks a numeric literal of its VALUE clause; ZERO stands for one (§2023:8.3.3.6.4 GR4).
*> §2023:13.18.49.4 GR3 gives a SAME AS subject the USAGE clause of the group its data-name-1 is in.
*>
*> EXPECTED VALUES, DERIVED. A OF G is 0 and so is S; S + 3 is 3. B OF U is 7. SET C-FIVE OF T2 TO FALSE stores
*> literal-4, 6. C OF U is 5. S has 4 bytes, a BINARY-LONG item (this implementation's size, §2023:13.18.60.4 GR12).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1312Z.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BINARY-LONG.
   05 A VALUE ZERO.
      88 A-Z VALUE ZERO.
   05 B VALUE 7.
   05 C VALUE 5.
      88 C-FIVE VALUE 5 WHEN SET TO FALSE IS 6.
01 S SAME AS A OF G.
01 T.
   05 T1 SAME AS A OF G.
   05 T2 SAME AS C OF G.
01 U SAME AS G.
01 N PIC 9(3).
PROCEDURE DIVISION.
MAIN-PARA.
    IF A-Z OF A OF G DISPLAY "ZERO" ELSE DISPLAY "NOT ZERO" END-IF
    IF A-Z OF S DISPLAY "ZERO" ELSE DISPLAY "NOT ZERO" END-IF
    ADD 3 TO S
    MOVE S TO N
    DISPLAY N
    MOVE B OF U TO N
    DISPLAY N
    SET C-FIVE OF T2 TO FALSE
    MOVE T2 TO N
    DISPLAY N
    IF C-FIVE OF C OF U DISPLAY "FIVE" ELSE DISPLAY "NOT FIVE" END-IF
    MOVE FUNCTION BYTE-LENGTH (S) TO N
    DISPLAY N
    STOP RUN.
END PROGRAM PB1312Z.
