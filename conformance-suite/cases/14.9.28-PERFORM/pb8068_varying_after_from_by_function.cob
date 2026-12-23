*>--- conformance-case
*> id: pb8068_varying_after_from_by_function
*> rules: [GR-14.9.28.4-12, 2002-GR-14.8.27.3-9, GR-8.4.3.2.4-6, 2014-GR-8.4.2.2.3-6, 2002-GR-8.4.2.2.3-5]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> "Item identification for identifier-3, identifier-4, identifier-6, identifier-7, index-name-2, and
*> index-name-4 is done each time the content of the data item referenced by the identifier or the index
*> referenced by the index-name is used in a setting or augmenting operation" (§2023:14.9.28.4 GR12,
*> §2014:14.9.27.3 GR9, §2002:14.8.27.3 GR9). The AFTER variable is set ahead of the loop and again inside it,
*> so its FROM function is activated at each, with the subscript I of that moment: 1 first, 2 after. Both
*> settings declared the identified storage under one name in nested scopes, and the generated program did not
*> compile (kb/Work PB8068).
*> N = 1 sets M from E(1) = 1 and prints 1 and 2; I is then 2, so N = 2 sets M from E(2) = 2 and prints 2
*> alone; the last setting, before N = 3 ends the statement, activates once more.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8068FG.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING BY REFERENCE A RETURNING R.
   DISPLAY "from " A MOVE A TO R GOBACK.
END FUNCTION PB8068FG.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8068P.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. FUNCTION PB8068FG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T. 02 E PIC 9(3) OCCURS 2.
01 I PIC 9(3) VALUE 1.
01 N PIC 9(3).
01 M PIC 9(3).
PROCEDURE DIVISION.
MP.
   MOVE 1 TO E(1) MOVE 2 TO E(2)
   PERFORM VARYING N FROM 1 BY 1 UNTIL N > 2
     AFTER M FROM FUNCTION PB8068FG(E(I)) BY 1 UNTIL M > 2
     DISPLAY N " " M MOVE 2 TO I
   END-PERFORM
   DISPLAY "test after"
   MOVE 1 TO I
   PERFORM WITH TEST AFTER VARYING N FROM 1 BY 1 UNTIL N > 1
     AFTER M FROM FUNCTION PB8068FG(E(I)) BY 1 UNTIL M > 1
     DISPLAY N " " M MOVE 2 TO I
   END-PERFORM
   STOP RUN.
END PROGRAM PB8068P.
