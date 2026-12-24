*>--- conformance-case
*> id: pb4555_set_index_to_expression
*> rules: [FMT-14.9.39.2, SR-14.9.39.3-3, GR-14.9.39.4-2, 2014-SR-14.9.35.2-3, 2014-GR-14.9.35.3-2]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4555, PB4613. Fails on the fault that record is of: SET index-name TO arithmetic-expression (and SET index-name
*> UP BY arithmetic-expression) is refused ("syntax error, unexpected +").
*> The program is legal and prints `5` (IX refers to occurrence N + 3 = 5, which holds the digit 5).
*> §2023:14.9.39.2: "arithmetic-expression-1". Format 1 (index-assignment): `SET {index-name-1 | identifier-1} ... TO
*> {arithmetic-expression-1 | index-name-2 | identifier-2}`.
*> §2023:14.9.39.3: "If identifier-1 references a data item of class index, arithmetic-expression-1 shall not be specified.".
*> The only restriction on arithmetic-expression-1 concerns an index data item receiver; IX is an index-name.
*> §2023:14.9.39.4: "index-name-1 is set to a value causing it to refer to the table element that would correspond in
*> occurrence number to that expression". General rule 2 a) 1. c.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4555FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 T.
   05 E PIC 9 OCCURS 9 TIMES INDEXED BY IX.
PROCEDURE DIVISION.
    MOVE "123456789" TO T
    SET IX TO N + 3
    DISPLAY E (IX)
    STOP RUN.
