*>--- conformance-case
*> id: length_of_a_based_entry_and_a_type_with_depending
*> rules: [RV-15.50.4-4, 2014-RV-15.46.3-4, 2002-RV-15.39.3-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:15.39.3 RV4, §2014:15.46.3 RV4 and §2023:15.50.4 RV4: the length
*> of a based item with no actual data and of a type declaration is that
*> of a receiving data item, any other length that of a sending data item.
*> K, the item of the DEPENDING phrase, is in the group: a receiving group
*> has the largest number of occurrences, 1 + 5 = 6, and a sending group
*> has as many as K says, 1 + 2 = 3 (the rules of the OCCURS clause).
*> The based item is asked before an ALLOCATE statement and after it.
*> G has its table two levels down ("any data description entry subordinate"):
*> with 2 in GK it is 1 + 2 = 3 long.
*> Fails if only the entries directly below the group are searched for the
*> DEPENDING phrase, if the length is taken from K where there is no K, or if the
*> length of the item with data is the largest one.
IDENTIFICATION DIVISION.
PROGRAM-ID. LENBASED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-G TYPEDEF.
   05 K PIC 9.
   05 T PIC X OCCURS 1 TO 5 DEPENDING ON K.
01 B BASED.
   05 BK PIC 9.
   05 BT PIC X OCCURS 1 TO 5 DEPENDING ON BK.
01 I TYPE T-G.
01 G.
   05 GK PIC 9.
   05 GI.
      10 GT PIC X OCCURS 1 TO 5 DEPENDING ON GK.
01 E PIC 9.
01 X REDEFINES E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION LENGTH(T-G)
    DISPLAY "TYPE                " X
    COMPUTE E = FUNCTION LENGTH(B)
    DISPLAY "BASED, NO DATA      " X
    ALLOCATE B
    MOVE 2 TO BK
    COMPUTE E = FUNCTION LENGTH(B)
    DISPLAY "BASED, WITH DATA    " X
    MOVE 2 TO K OF I
    COMPUTE E = FUNCTION LENGTH(I)
    DISPLAY "ITEM OF THE TYPE    " X
    MOVE 2 TO GK
    COMPUTE E = FUNCTION LENGTH(G)
    DISPLAY "INNER TABLE         " X
    STOP RUN.
